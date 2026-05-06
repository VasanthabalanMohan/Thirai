import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_services.dart';
import '../models/movie_model.dart';
import 'movie_details_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _api = ApiService();
  final _searchCtrl = TextEditingController();
  List<Movie> _results = [];
  bool _loading = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    setState(() { _query = q; _loading = q.isNotEmpty; });
    if (q.isEmpty) { setState(() => _results = []); return; }
    final res = await _api.searchMovies(q);
    if (mounted) setState(() { _results = res; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: TextField(
          controller: _searchCtrl,
          onChanged: _search,
          style: const TextStyle(color: Colors.white),
          autofocus: false,
          decoration: InputDecoration(
            hintText: 'Search Tamil movies...',
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      _searchCtrl.clear();
                      _search('');
                    },
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFF1F2932),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C030)))
          : _query.isEmpty
              ? _BrowseMenu(api: _api)
              : _results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off,
                              color: Colors.grey, size: 64),
                          const SizedBox(height: 12),
                          Text('No Tamil movies found for "$_query"',
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : _SearchResultsGrid(movies: _results),
    );
  }
}

class _SearchResultsGrid extends StatelessWidget {
  final List<Movie> movies;
  const _SearchResultsGrid({required this.movies});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.65,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: movies.length,
      itemBuilder: (context, i) {
        final movie = movies[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MovieDetailsPage(movie: movie)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: movie.posterUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: const Color(0xFF1F2932),
                    child: const Icon(Icons.movie, color: Colors.grey),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    color: Colors.black.withOpacity(0.7),
                    child: Text(
                      movie.title,
                      style: GoogleFonts.outfit(
                          color: Colors.white, fontSize: 9),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BrowseMenu extends StatelessWidget {
  final ApiService api;
  const _BrowseMenu({required this.api});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('BROWSE BY',
            style: GoogleFonts.outfit(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 2)),
        const SizedBox(height: 12),

        // Genre Grid
        Text('GENRES',
            style: GoogleFonts.outfit(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 3,
          children: ApiService.tamilGenres.entries.map((e) {
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _GenrePage(
                      genreName: e.key, genreId: e.value),
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: const Color(0xFF2C3440)),
                  color: const Color(0xFF1F2932),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.centerLeft,
                child: Text(e.key,
                    style: GoogleFonts.outfit(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 20),
        Text('SORT BY',
            style: GoogleFonts.outfit(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
        const SizedBox(height: 10),
        ...[
          ('Most Popular', 'popularity.desc'),
          ('Highest Rated', 'vote_average.desc'),
          ('Newest First', 'release_date.desc'),
          ('Oldest First', 'release_date.asc'),
        ].map(
          (item) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.$1,
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            trailing: const Icon(Icons.chevron_right,
                color: Colors.white24, size: 20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _SortedMoviesPage(
                    title: item.$1, sortBy: item.$2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GenrePage extends StatelessWidget {
  final String genreName;
  final int genreId;
  const _GenrePage({required this.genreName, required this.genreId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(title: Text(genreName, style: GoogleFonts.outfit(fontWeight: FontWeight.bold))),
      body: FutureBuilder<List<Movie>>(
        future: ApiService().fetchTamilMovies(genreId: genreId, sortBy: 'popularity.desc'),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00C030)));
          }
          return _PosterGrid(movies: snap.data!);
        },
      ),
    );
  }
}

class _SortedMoviesPage extends StatelessWidget {
  final String title;
  final String sortBy;
  const _SortedMoviesPage({required this.title, required this.sortBy});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(title: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold))),
      body: FutureBuilder<List<Movie>>(
        future: ApiService().fetchTamilMovies(sortBy: sortBy),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00C030)));
          }
          return _PosterGrid(movies: snap.data!);
        },
      ),
    );
  }
}

class _PosterGrid extends StatelessWidget {
  final List<Movie> movies;
  const _PosterGrid({required this.movies});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, childAspectRatio: 0.65,
        crossAxisSpacing: 8, mainAxisSpacing: 8,
      ),
      itemCount: movies.length,
      itemBuilder: (context, i) {
        final m = movies[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MovieDetailsPage(movie: m)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: CachedNetworkImage(
              imageUrl: m.posterUrl, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                color: const Color(0xFF1F2932),
                child: const Icon(Icons.movie, color: Colors.grey),
              ),
            ),
          ),
        );
      },
    );
  }
}
