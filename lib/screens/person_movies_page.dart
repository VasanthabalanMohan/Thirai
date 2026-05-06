import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_services.dart';
import '../models/movie_model.dart';
import 'movie_details_page.dart';

class PersonMoviesPage extends StatelessWidget {
  final int personId;
  final String personName;
  const PersonMoviesPage(
      {super.key, required this.personId, required this.personName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(personName,
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold, fontSize: 15)),
            Text('Filmography',
                style: GoogleFonts.outfit(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
      body: FutureBuilder<List<Movie>>(
        future: ApiService().fetchMoviesByPerson(personId),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C030)),
            );
          }
          final movies =
              snap.data!.where((m) => m.posterPath.isNotEmpty).toList();
          if (movies.isEmpty) {
            return const Center(
              child: Text('No films found.', style: TextStyle(color: Colors.grey)),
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
            itemCount: movies.length,
            itemBuilder: (context, i) {
              final m = movies[i];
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
                      child: const Icon(Icons.movie, color: Colors.grey),
                    ),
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
