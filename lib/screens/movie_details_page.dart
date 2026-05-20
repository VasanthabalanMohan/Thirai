import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import '../models/community_model.dart';
import '../services/api_services.dart';
import '../services/firestore_service.dart';
import 'person_movies_page.dart';

class MovieDetailsPage extends StatefulWidget {
  final Movie movie;
  const MovieDetailsPage({super.key, required this.movie});

  @override
  State<MovieDetailsPage> createState() => _MovieDetailsPageState();
}

class _MovieDetailsPageState extends State<MovieDetailsPage> {
  final _api = ApiService();
  final _firestore = FirestoreService();
  late String _uid;

  bool _inWatchlist = false;
  bool _isLiked = false;
  double _userRating = 0;

  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (_uid.isNotEmpty) _loadUserState();
  }

  Future<void> _loadUserState() async {
    final inWl = await _firestore.isInWatchlist(_uid, widget.movie.id);
    final liked = await _firestore.isMovieLiked(_uid, widget.movie.id);
    if (mounted) setState(() { _inWatchlist = inWl; _isLiked = liked; });
  }

  Future<void> _toggleWatchlist() async {
    if (_uid.isEmpty) return;
    if (_inWatchlist) {
      await _firestore.removeFromWatchlist(_uid, widget.movie.id);
    } else {
      await _firestore.addToWatchlist(_uid, {
        'id': widget.movie.id,
        'title': widget.movie.title,
        'posterPath': widget.movie.posterPath,
        'rating': widget.movie.rating,
        'releaseDate': widget.movie.releaseDate,
      });
    }
    setState(() => _inWatchlist = !_inWatchlist);
  }

  Future<void> _toggleLike() async {
    if (_uid.isEmpty) return;
    await _firestore.toggleLikeMovie(_uid, {
      'id': widget.movie.id,
      'title': widget.movie.title,
      'posterPath': widget.movie.posterPath,
    });
    setState(() => _isLiked = !_isLiked);
  }

  void _showLogFilmDialog(Map<String, dynamic> details) {
    double tempRating = _userRating;
    final reviewCtrl = TextEditingController();
    bool spoiler = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1F2932),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setBS) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('LOG FILM',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    letterSpacing: 2,
                  )),
              Text(widget.movie.title,
                  style: GoogleFonts.outfit(
                      color: const Color(0xFF00C030), fontSize: 14)),
              const SizedBox(height: 20),
              Center(
                child: RatingBar.builder(
                  initialRating: tempRating,
                  minRating: 0.5,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemSize: 36,
                  itemBuilder: (_, __) =>
                      const Icon(Icons.star, color: Color(0xFF00C030)),
                  onRatingUpdate: (r) => setBS(() => tempRating = r),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reviewCtrl,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Add a review (optional)...',
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: const Color(0xFF14181C),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Switch(
                    value: spoiler,
                    activeThumbColor: const Color(0xFF00C030),
                    onChanged: (v) => setBS(() => spoiler = v),
                  ),
                  const Text('Contains spoilers',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_uid.isEmpty) return;
                    final navigator = Navigator.of(ctx);
                    final messenger = ScaffoldMessenger.of(context);
                    final user = FirebaseAuth.instance.currentUser!;
                    final review = ReviewModel(
                      id: '',
                      movieId: widget.movie.id,
                      movieTitle: widget.movie.title,
                      moviePoster: widget.movie.posterPath,
                      movieYear: widget.movie.year,
                      authorId: _uid,
                      authorName: user.displayName ?? 'User',
                      rating: tempRating,
                      text: reviewCtrl.text.trim(),
                      containsSpoiler: spoiler,
                      createdAt: DateTime.now(),
                    );
                    await _firestore.addReview(review);

                    // Also add diary entry
                    await _firestore.addDiaryEntry(
                      _uid,
                      DiaryEntry(
                        id: '',
                        movieId: widget.movie.id,
                        movieTitle: widget.movie.title,
                        moviePoster: widget.movie.posterPath,
                        movieYear: widget.movie.year,
                        rating: tempRating,
                        watchedOn: DateTime.now(),
                      ),
                    );

                    if (!mounted) return;
                    setState(() => _userRating = tempRating);
                    navigator.pop();
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Film logged!'),
                        backgroundColor: Color(0xFF00C030),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text('SAVE LOG'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _api.fetchMovieDetails(widget.movie.id),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C030)),
            );
          }

          final data = snap.data!;
          final cast = (data['credits']?['cast'] as List?) ?? [];
          final crew = (data['credits']?['crew'] as List?) ?? [];
          final videos = (data['videos']?['results'] as List?) ?? [];
          final director = crew.firstWhere(
            (e) => e['job'] == 'Director',
            orElse: () => {'name': 'Unknown', 'id': 0},
          );
          final trailer = videos.firstWhere(
            (v) => v['type'] == 'Trailer' && v['site'] == 'YouTube',
            orElse: () => null,
          );
          final runtime = data['runtime'] ?? 0;
          final genres = (data['genres'] as List?)
                  ?.map((g) => g['name'] as String)
                  .toList() ??
              [];

          return CustomScrollView(
            slivers: [
              // ── Cinematic Backdrop ─────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: const Color(0xFF14181C),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: widget.movie.backdropUrl,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0xFF14181C),
                            ],
                          ),
                        ),
                      ),
                      // Trailer button overlay
                      if (trailer != null)
                        Center(
                          child: GestureDetector(
                            onTap: () async {
                              final url = Uri.parse(
                                  'https://youtube.com/watch?v=${trailer['key']}');
                              if (await canLaunchUrl(url)) {
                                await launchUrl(url,
                                    mode: LaunchMode.externalApplication);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.play_arrow,
                                  color: Colors.white, size: 36),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Title Row ─────────────────────────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.movie.title,
                                    style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                const Text('DIRECTED BY',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                                GestureDetector(
                                  onTap: () {
                                    if (director['id'] != 0) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PersonMoviesPage(
                                            personId: director['id'],
                                            personName: director['name'],
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text(
                                    director['name'],
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${widget.movie.year}  •  ${runtime}m',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: CachedNetworkImage(
                              imageUrl: widget.movie.posterUrl,
                              width: 80,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ── Genre Chips ───────────────────────────────────
                      if (genres.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: genres
                              .map(
                                (g) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: const Color(0xFF2C3440)),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(g,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 11)),
                                ),
                              )
                              .toList(),
                        ),

                      const SizedBox(height: 16),

                      // ── Action Buttons ────────────────────────────────
                      Row(
                        children: [
                          _ActionBtn(
                            icon: _inWatchlist
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            label: _inWatchlist ? 'Watchlist ✓' : 'Watchlist',
                            active: _inWatchlist,
                            onTap: _toggleWatchlist,
                          ),
                          const SizedBox(width: 10),
                          _ActionBtn(
                            icon: _isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            label: 'Like',
                            active: _isLiked,
                            onTap: _toggleLike,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showLogFilmDialog(data),
                              icon: const Icon(Icons.edit_note, size: 18),
                              label: const Text('Log Film'),
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // ── TMDB Rating ───────────────────────────────────
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (i) => Icon(
                              i < (widget.movie.rating / 2).round()
                                  ? Icons.star
                                  : Icons.star_border,
                              color: const Color(0xFF00C030),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${widget.movie.rating.toStringAsFixed(1)} / 10 TMDB',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // ── Overview ──────────────────────────────────────
                      Text(widget.movie.overview,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.5)),

                      const SizedBox(height: 24),

                      // ── Cast ─────────────────────────────────────────
                      Text('CAST',
                          style: GoogleFonts.outfit(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            fontSize: 12,
                          )),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 110,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: cast.length > 10 ? 10 : cast.length,
                          itemBuilder: (context, i) {
                            final p = cast[i];
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PersonMoviesPage(
                                    personId: p['id'],
                                    personName: p['name'],
                                  ),
                                ),
                              ),
                              child: Container(
                                width: 70,
                                margin: const EdgeInsets.only(right: 12),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor:
                                          const Color(0xFF2C3440),
                                      backgroundImage:
                                          p['profile_path'] != null
                                              ? NetworkImage(
                                                  'https://image.tmdb.org/t/p/w200${p['profile_path']}')
                                              : null,
                                      child: p['profile_path'] == null
                                          ? const Icon(Icons.person,
                                              color: Colors.grey)
                                          : null,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      p['name'],
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10),
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── User Reviews ─────────────────────────────────
                      Text('REVIEWS',
                          style: GoogleFonts.outfit(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            fontSize: 12,
                          )),
                      const SizedBox(height: 10),
                      _MovieReviewsSection(
                          movieId: widget.movie.id,
                          firestoreService: _firestore),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.icon,
      required this.label,
      required this.active,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border:
              Border.all(color: active ? const Color(0xFF00C030) : const Color(0xFF2C3440)),
          borderRadius: BorderRadius.circular(8),
          color: active
              ? const Color(0xFF00C030).withValues(alpha: 0.1)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(icon,
                color: active ? const Color(0xFF00C030) : Colors.grey,
                size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  color: active ? const Color(0xFF00C030) : Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                )),
          ],
        ),
      ),
    );
  }
}

class _MovieReviewsSection extends StatelessWidget {
  final int movieId;
  final FirestoreService firestoreService;
  const _MovieReviewsSection(
      {required this.movieId, required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ReviewModel>>(
      stream: firestoreService.movieReviewsStream(movieId),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Text('No reviews yet. Log this film!',
              style: TextStyle(color: Colors.grey, fontSize: 13));
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snap.data!.length,
          separatorBuilder: (_, __) =>
              const Divider(color: Colors.white10, height: 20),
          itemBuilder: (_, i) {
            final r = snap.data![i];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: const Color(0xFF2C3440),
                      child: Text(
                        r.authorName.isNotEmpty ? r.authorName[0].toUpperCase() : 'U',
                        style: const TextStyle(
                            color: Color(0xFF00C030), fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(r.authorName,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                    const Spacer(),
                    ...List.generate(
                      5,
                      (i) => Icon(
                        i < r.rating.round() ? Icons.star : Icons.star_border,
                        color: const Color(0xFF00C030),
                        size: 12,
                      ),
                    ),
                  ],
                ),
                if (r.text.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  if (r.containsSpoiler)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('SPOILER',
                          style: TextStyle(
                              color: Colors.orangeAccent, fontSize: 10)),
                    ),
                  const SizedBox(height: 4),
                  Text(r.text,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13, height: 1.4)),
                ],
              ],
            );
          },
        );
      },
    );
  }
}
