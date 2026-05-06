import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';

class ApiService {
  final String apiKey = "2eada864fe4017e90363d55a38cf6421";
  final String baseUrl = "https://api.themoviedb.org/3";
  static const String tamilLang = "ta";

  // ─── 1. Tamil Movies with filters ───────────────────────────────────────────
  Future<List<Movie>> fetchTamilMovies({
    int page = 1,
    String? sortBy,
    int? genreId,
    String? year,
    String? yearGte,
    String? yearLte,
  }) async {
    try {
      String url =
          '$baseUrl/discover/movie?api_key=$apiKey&with_original_language=$tamilLang&region=IN';
      if (sortBy != null) url += '&sort_by=$sortBy';
      if (genreId != null) url += '&with_genres=$genreId';
      if (year != null) url += '&primary_release_year=$year';
      if (yearGte != null) url += '&primary_release_date.gte=$yearGte-01-01';
      if (yearLte != null) url += '&primary_release_date.lte=$yearLte-12-31';
      url += '&page=$page';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['results'] as List).map((m) => Movie.fromJson(m)).toList();
      }
    } catch (e) {
      print("API Error (fetchTamilMovies): $e");
    }
    return [];
  }

  // ─── 2. Trending Tamil Movies (week) ────────────────────────────────────────
  Future<List<Movie>> fetchTrendingTamil() async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/discover/movie?api_key=$apiKey&with_original_language=$tamilLang&sort_by=popularity.desc&region=IN'),
      );
      if (response.statusCode == 200) {
        return (json.decode(response.body)['results'] as List)
            .map((m) => Movie.fromJson(m))
            .toList();
      }
    } catch (e) {
      print("API Error (fetchTrendingTamil): $e");
    }
    return [];
  }

  // ─── 3. Top Rated Tamil Movies ───────────────────────────────────────────────
  Future<List<Movie>> fetchTopRatedTamil({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/discover/movie?api_key=$apiKey&with_original_language=$tamilLang&sort_by=vote_average.desc&vote_count.gte=200&page=$page'),
      );
      if (response.statusCode == 200) {
        return (json.decode(response.body)['results'] as List)
            .map((m) => Movie.fromJson(m))
            .toList();
      }
    } catch (e) {
      print("API Error (fetchTopRatedTamil): $e");
    }
    return [];
  }

  // ─── 4. New Releases (current year Tamil) ────────────────────────────────────
  Future<List<Movie>> fetchNewReleases() async {
    final year = DateTime.now().year.toString();
    return fetchTamilMovies(
        sortBy: 'release_date.desc', year: year);
  }

  // ─── 5. Search Tamil Movies ──────────────────────────────────────────────────
  Future<List<Movie>> searchMovies(String query) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/search/movie?api_key=$apiKey&query=${Uri.encodeComponent(query)}&with_original_language=$tamilLang',
        ),
      );
      if (response.statusCode == 200) {
        return (json.decode(response.body)['results'] as List)
            .map((m) => Movie.fromJson(m))
            .toList();
      }
    } catch (e) {
      print("API Error (searchMovies): $e");
    }
    return [];
  }

  Future<List<Movie>> searchTamilMovies(String query) => searchMovies(query);

  // ─── 6. Movie Details (credits + videos + reviews) ───────────────────────────
  Future<Map<String, dynamic>> fetchMovieDetails(int movieId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/movie/$movieId?api_key=$apiKey&append_to_response=credits,reviews,videos',
        ),
      );
      if (response.statusCode == 200) return json.decode(response.body);
    } catch (e) {
      print("API Error (fetchMovieDetails): $e");
    }
    return {};
  }

  // ─── 7. Movies by Person ─────────────────────────────────────────────────────
  Future<List<Movie>> fetchMoviesByPerson(int personId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/person/$personId/movie_credits?api_key=$apiKey'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final combined = [
          ...(data['cast'] ?? []),
          ...(data['crew'] ?? [])
        ];
        return combined.map((m) => Movie.fromJson(m)).toList();
      }
    } catch (e) {
      print("API Error (fetchMoviesByPerson): $e");
    }
    return [];
  }

  // ─── 8. Similar Tamil Movies ─────────────────────────────────────────────────
  Future<List<Movie>> fetchSimilarMovies(int movieId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/movie/$movieId/similar?api_key=$apiKey'),
      );
      if (response.statusCode == 200) {
        return (json.decode(response.body)['results'] as List)
            .map((m) => Movie.fromJson(m))
            .toList();
      }
    } catch (e) {
      print("API Error (fetchSimilarMovies): $e");
    }
    return [];
  }

  // ─── 9. Global Reviews (for feed, TMDB-sourced) ──────────────────────────────
  Future<List<dynamic>> fetchGlobalReviews() async {
    try {
      final trendingRes = await http.get(
        Uri.parse(
            '$baseUrl/discover/movie?api_key=$apiKey&with_original_language=$tamilLang&sort_by=popularity.desc'),
      );
      if (trendingRes.statusCode == 200) {
        final movies =
            json.decode(trendingRes.body)['results'] as List<dynamic>;
        List<dynamic> allReviews = [];
        for (var i = 0; i < 5 && i < movies.length; i++) {
          final revRes = await http.get(
            Uri.parse(
                '$baseUrl/movie/${movies[i]['id']}/reviews?api_key=$apiKey'),
          );
          if (revRes.statusCode == 200) {
            var results = json.decode(revRes.body)['results'] as List;
            for (var r in results) {
              r['movie_title'] = movies[i]['title'];
              r['movie_poster'] = movies[i]['poster_path'];
              r['release_year'] =
                  movies[i]['release_date']?.substring(0, 4) ?? "";
            }
            allReviews.addAll(results);
          }
        }
        return allReviews;
      }
    } catch (e) {
      print("API Error (fetchGlobalReviews): $e");
    }
    return [];
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────
  static const Map<String, int> tamilGenres = {
    "Action": 28,
    "Comedy": 35,
    "Drama": 18,
    "Thriller": 53,
    "Romance": 10749,
    "Horror": 27,
    "Family": 10751,
    "Crime": 80,
    "Mystery": 9648,
  };
}
