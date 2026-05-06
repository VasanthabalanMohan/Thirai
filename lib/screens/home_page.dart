import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_services.dart';
import '../services/firestore_service.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import 'movie_details_page.dart';
import 'top_movies_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = ApiService();
  final _firestore = FirestoreService();
  final _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            backgroundColor: const Color(0xFF14181C),
            title: Row(
              children: [
                Image.asset('assets/logo.png', height: 32),
                const SizedBox(width: 10),
                Text(
                  'THIRAI',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bar_chart, color: Color(0xFF00C030)),
                tooltip: 'Top Tamil Films',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TopMoviesPage()),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero Banner ──────────────────────────────────────────
                _HeroBanner(api: _api),
                const SizedBox(height: 24),

                // ── Trending Now ─────────────────────────────────────────
                _SectionHeader(
                    title: 'TRENDING NOW',
                    onSeeAll: () => _navigateToCategory(context, 'Trending',
                        sortBy: 'popularity.desc')),
                _MovieCarousel(future: _api.fetchTrendingTamil()),
                const SizedBox(height: 24),

                // ── New Releases ─────────────────────────────────────────
                _SectionHeader(
                    title: 'NEW RELEASES',
                    onSeeAll: () => _navigateToCategory(
                        context, 'New Releases',
                        sortBy: 'release_date.desc')),
                _MovieCarousel(future: _api.fetchNewReleases()),
                const SizedBox(height: 24),

                // ── Top Rated ────────────────────────────────────────────
                _SectionHeader(
                    title: 'TOP RATED',
                    onSeeAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const TopMoviesPage()),
                        )),
                _MovieCarousel(future: _api.fetchTopRatedTamil()),
                const SizedBox(height: 24),

                // ── Recent Reviews Feed ──────────────────────────────────
                _SectionHeader(title: 'RECENT REVIEWS', onSeeAll: null),
                _ReviewsFeed(firestoreService: _firestore),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToCategory(BuildContext context, String title,
      {String? sortBy}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _CategoryPage(title: title, sortBy: sortBy),
      ),
    );
  }
}

// ─── Hero Banner ───────────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final ApiService api;
  const _HeroBanner({required this.api});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Movie>>(
      future: api.fetchTrendingTamil(),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const SizedBox(
            height: 260,
            child: Center(
                child: CircularProgressIndicator(color: Color(0xFF00C030))),
          );
        }
        final movie = snap.data![0];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MovieDetailsPage(movie: movie)),
          ),
          child: Stack(
            children: [
              CachedNetworkImage(
                imageUrl: movie.backdropUrl,
                height: 280,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Container(
                height: 280,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      const Color(0xFF14181C).withOpacity(0.95),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                right: 100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C030),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('POPULAR THIS WEEK',
                          style: GoogleFonts.outfit(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      movie.title,
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star,
                            color: Color(0xFF00C030), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${movie.rating.toStringAsFixed(1)}  •  ${movie.year}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: CachedNetworkImage(
                    imageUrl: movie.posterUrl,
                    width: 72,
                    height: 108,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Section Header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 1.5,
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text('See all',
                  style: GoogleFonts.outfit(
                      color: const Color(0xFF00C030), fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

// ─── Horizontal Movie Carousel ─────────────────────────────────────────────────
class _MovieCarousel extends StatelessWidget {
  final Future<List<Movie>> future;
  const _MovieCarousel({required this.future});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Movie>>(
      future: future,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(
            height: 160,
            child: Center(
                child: CircularProgressIndicator(color: Color(0xFF00C030))),
          );
        }
        return SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: snap.data!.length,
            itemBuilder: (context, i) {
              final movie = snap.data![i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MovieDetailsPage(movie: movie)),
                ),
                child: Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CachedNetworkImage(
                      imageUrl: movie.posterUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          color: const Color(0xFF1F2932)),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFF1F2932),
                        child: const Icon(Icons.movie, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ─── Reviews Feed ──────────────────────────────────────────────────────────────
class _ReviewsFeed extends StatelessWidget {
  final FirestoreService firestoreService;
  const _ReviewsFeed({required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ReviewModel>>(
      stream: firestoreService.globalReviewFeedStream(limit: 10),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child:
                  Text('No reviews yet. Be the first!',
                      style: TextStyle(color: Colors.grey)),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: snap.data!.length,
          separatorBuilder: (_, __) =>
              const Divider(color: Colors.white10, height: 24),
          itemBuilder: (context, i) => _ReviewCard(review: snap.data![i]),
        );
      },
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: CachedNetworkImage(
            imageUrl: review.moviePoster.isNotEmpty
                ? 'https://image.tmdb.org/t/p/w200${review.moviePoster}'
                : '',
            width: 52,
            height: 78,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(
                width: 52,
                height: 78,
                color: const Color(0xFF1F2932),
                child: const Icon(Icons.movie, color: Colors.grey, size: 16)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                review.movieTitle,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Row(
                children: [
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < review.rating.round()
                          ? Icons.star
                          : Icons.star_border,
                      color: const Color(0xFF00C030),
                      size: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    review.authorName,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
              if (review.text.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  review.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Category Page (used by "See all") ────────────────────────────────────────
class _CategoryPage extends StatelessWidget {
  final String title;
  final String? sortBy;
  final int? genreId;
  final String? year;
  const _CategoryPage(
      {required this.title, this.sortBy, this.genreId, this.year});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<List<Movie>>(
        future: ApiService().fetchTamilMovies(
            sortBy: sortBy, genreId: genreId, year: year),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00C030)));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.65,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: snap.data!.length,
            itemBuilder: (context, i) {
              final movie = snap.data![i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MovieDetailsPage(movie: movie)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: CachedNetworkImage(
                    imageUrl: movie.posterUrl,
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
