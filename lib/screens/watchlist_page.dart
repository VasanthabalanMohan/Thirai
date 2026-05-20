import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';
import '../models/movie_model.dart';
import 'movie_details_page.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text('MY WATCHLIST',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800, letterSpacing: 2)),
      ),
      body: uid.isEmpty
          ? const Center(
              child: Text('Sign in to view watchlist',
                  style: TextStyle(color: Colors.grey)))
          : StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreService().watchlistStream(uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: Color(0xFF00C030)),
                  );
                }
                if (snap.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bookmark_border,
                            color: Colors.grey, size: 72),
                        const SizedBox(height: 16),
                        Text('Your watchlist is empty',
                            style: GoogleFonts.outfit(
                                color: Colors.grey, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text('Add Tamil movies to watch later!',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  );
                }

                final movies = snap.data!;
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
                  itemBuilder: (_, i) {
                    final m = movies[i];
                    final movie = Movie(
                      id: m['id'] ?? 0,
                      title: m['title'] ?? '',
                      posterPath: m['posterPath'] ?? '',
                      backdropPath: '',
                      overview: '',
                      rating: ((m['rating'] ?? 0) as num).toDouble(),
                      releaseDate: m['releaseDate'] ?? '',
                    );
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => MovieDetailsPage(movie: movie)),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: CachedNetworkImage(
                              imageUrl: movie.posterUrl,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                color: const Color(0xFF1F2932),
                                child: const Icon(Icons.movie,
                                    color: Colors.grey),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => FirestoreService()
                                  .removeFromWatchlist(uid, movie.id),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.bookmark,
                                    color: Color(0xFF00C030), size: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
