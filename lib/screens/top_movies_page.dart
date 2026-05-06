import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_services.dart';
import '../models/movie_model.dart';
import 'movie_details_page.dart';

class TopMoviesPage extends StatefulWidget {
  const TopMoviesPage({super.key});

  @override
  State<TopMoviesPage> createState() => _TopMoviesPageState();
}

class _TopMoviesPageState extends State<TopMoviesPage> {
  final _api = ApiService();
  List<Movie> _movies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTopMovies();
  }

  Future<void> _loadTopMovies() async {
    // Fetch multiple pages for a large "Top 250"
    final futures = [
      _api.fetchTopRatedTamil(page: 1),
      _api.fetchTopRatedTamil(page: 2),
      _api.fetchTopRatedTamil(page: 3),
      _api.fetchTopRatedTamil(page: 4),
      _api.fetchTopRatedTamil(page: 5),
    ];
    final results = await Future.wait(futures);
    final all = results.expand((r) => r).toList();

    // Weighted rating: rating × log(votes+1)
    all.sort((a, b) => b.rating.compareTo(a.rating));

    if (mounted) setState(() { _movies = all.take(250).toList(); _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TOP TAMIL FILMS',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 16)),
            Text('Ranked by rating', style: GoogleFonts.outfit(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00C030)))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _movies.length,
              itemBuilder: (context, i) {
                final movie = _movies[i];
                return _TopMovieTile(rank: i + 1, movie: movie);
              },
            ),
    );
  }
}

class _TopMovieTile extends StatelessWidget {
  final int rank;
  final Movie movie;
  const _TopMovieTile({required this.rank, required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MovieDetailsPage(movie: movie)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Rank number
            SizedBox(
              width: 40,
              child: Text(
                rank.toString(),
                style: GoogleFonts.outfit(
                  color: rank <= 3 ? const Color(0xFF00C030) : Colors.grey,
                  fontWeight: FontWeight.w800,
                  fontSize: rank <= 3 ? 20 : 16,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(width: 12),

            // Poster
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: CachedNetworkImage(
                    imageUrl: movie.posterUrl,
                    width: 48,
                    height: 72,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                      width: 48, height: 72,
                      color: const Color(0xFF1F2932),
                      child: const Icon(Icons.movie, color: Colors.grey, size: 16),
                    ),
                  ),
                ),
                if (rank <= 3)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C030),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        rank == 1 ? '🥇' : rank == 2 ? '🥈' : '🥉',
                        style: const TextStyle(fontSize: 8),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movie.year,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),

            // Rating badge
            Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFF00C030), size: 14),
                    const SizedBox(width: 3),
                    Text(
                      movie.rating.toStringAsFixed(1),
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const Text('/10', style: TextStyle(color: Colors.grey, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
