import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_services.dart';
import '../models/movie_model.dart';
import 'movie_details_page.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DecadePickerPage extends StatelessWidget {
  const DecadePickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    // Decades from 1950s to current
    final decades = <String>[];
    for (int y = (currentYear ~/ 10) * 10; y >= 1950; y -= 10) {
      decades.add('${y}s');
    }

    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text('Browse by Decade',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        itemCount: decades.length,
        itemBuilder: (context, i) {
          final decade = decades[i];
          final startYear = int.parse(decade.replaceAll('s', ''));
          final endYear = startYear + 9;
          return ListTile(
            title: Text(decade,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            subtitle: Text('$startYear – $endYear',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            trailing:
                const Icon(Icons.chevron_right, color: Colors.white24),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => YearRangeMoviesPage(
                  title: decade,
                  yearGte: startYear.toString(),
                  yearLte: endYear.toString(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class YearRangeMoviesPage extends StatelessWidget {
  final String title;
  final String yearGte;
  final String yearLte;
  const YearRangeMoviesPage({
    super.key,
    required this.title,
    required this.yearGte,
    required this.yearLte,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text('Tamil Films: $title',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<List<Movie>>(
        future: ApiService().fetchTamilMovies(
          yearGte: yearGte,
          yearLte: yearLte,
          sortBy: 'release_date.desc',
        ),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00C030)));
          }
          if (snap.data!.isEmpty) {
            return const Center(
              child: Text('No films found in this period.',
                  style: TextStyle(color: Colors.grey)),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.65,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: snap.data!.length,
            itemBuilder: (_, i) {
              final m = snap.data![i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MovieDetailsPage(movie: m)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: CachedNetworkImage(
                    imageUrl: m.posterUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFF1F2932),
                        child: const Icon(Icons.movie, color: Colors.grey)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
