import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../services/firestore_service.dart';
import '../models/review_model.dart';
import '../models/community_model.dart';
import 'auth_page.dart';
import 'watchlist_page.dart';
import 'diary_page.dart';

class ProfilePage extends StatefulWidget {
  final String? userId; // null = current user
  const ProfilePage({super.key, this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  final _firebase = FirebaseService();
  final _firestore = FirestoreService();
  late TabController _tabController;
  late String _viewingUid;
  String? _currentUid;

  @override
  void initState() {
    super.initState();
    _currentUid = FirebaseAuth.instance.currentUser?.uid;
    _viewingUid = widget.userId ?? _currentUid ?? '';
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _isOwnProfile => _viewingUid == _currentUid;

  Future<void> _signOut() async {
    await _firebase.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_viewingUid.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF14181C),
        body: Center(child: Text('Not logged in', style: TextStyle(color: Colors.grey))),
      );
    }

    return StreamBuilder<Map<String, dynamic>?>(
      stream: _firebase.userStream(_viewingUid),
      builder: (context, snap) {
        final user = snap.data;
        final username = user?['displayName'] ?? user?['username'] ?? 'User';
        final bio = user?['bio'] ?? '';
        final filmCount = user?['filmCount'] ?? 0;
        final reviewCount = user?['reviewCount'] ?? 0;
        final listsCount = user?['listsCount'] ?? 0;
        final followers = (user?['followers'] as List?)?.length ?? 0;
        final following = (user?['following'] as List?)?.length ?? 0;
        final profilePic = user?['profilePicUrl'] ?? '';

        return Scaffold(
          backgroundColor: const Color(0xFF14181C),
          appBar: AppBar(
            title: Text(
              username.toString().toUpperCase(),
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            actions: _isOwnProfile
                ? [
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.grey),
                      onPressed: _signOut,
                    ),
                  ]
                : null,
          ),
          body: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Avatar
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: const Color(0xFF2C3440),
                      backgroundImage: profilePic.isNotEmpty
                          ? NetworkImage(profilePic)
                          : null,
                      child: profilePic.isEmpty
                          ? Text(
                              username.toString().isNotEmpty
                                  ? username.toString()[0].toUpperCase()
                                  : 'U',
                              style: GoogleFonts.outfit(
                                  color: const Color(0xFF00C030),
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(username.toString(),
                        style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    if (bio.toString().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(bio.toString(),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                          textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 16),

                    // Stats Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _StatChip(label: 'FILMS', value: filmCount.toString()),
                        _divider(),
                        _StatChip(label: 'REVIEWS', value: reviewCount.toString()),
                        _divider(),
                        _StatChip(label: 'LISTS', value: listsCount.toString()),
                        _divider(),
                        _StatChip(label: 'FOLLOWERS', value: followers.toString()),
                        _divider(),
                        _StatChip(label: 'FOLLOWING', value: following.toString()),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Quick action buttons
                    if (_isOwnProfile)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const WatchlistPage())),
                            icon: const Icon(Icons.bookmark_border, size: 16, color: Color(0xFF00C030)),
                            label: const Text('Watchlist', style: TextStyle(color: Color(0xFF00C030))),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF00C030)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const DiaryPage())),
                            icon: const Icon(Icons.book_outlined, size: 16, color: Colors.white70),
                            label: const Text('Diary', style: TextStyle(color: Colors.white70)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF2C3440)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                          ),
                        ],
                      ),
                    if (!_isOwnProfile && _currentUid != null)
                      _FollowButton(
                        currentUid: _currentUid!,
                        targetUid: _viewingUid,
                        firebase: _firebase,
                      ),
                    const SizedBox(height: 8),

                  ],
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabBarDelegate(
                  TabBar(
                    controller: _tabController,
                    indicatorColor: const Color(0xFF00C030),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.grey,
                    labelStyle:
                        GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 12),
                    tabs: const [
                      Tab(text: 'ACTIVITY'),
                      Tab(text: 'FILMS'),
                      Tab(text: 'REVIEWS'),
                      Tab(text: 'LISTS'),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _ActivityTab(uid: _viewingUid, firestoreService: _firestore),
                _WatchedFilmsTab(uid: _viewingUid, firestoreService: _firestore),
                _ReviewsTab(uid: _viewingUid, firestoreService: _firestore),
                _ListsTab(uid: _viewingUid, firestoreService: _firestore),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _divider() => Container(
      height: 30, width: 1, color: const Color(0xFF2C3440),
      margin: const EdgeInsets.symmetric(horizontal: 12));
}

// ─── Follow Button Widget ──────────────────────────────────────────────────────
class _FollowButton extends StatefulWidget {
  final String currentUid;
  final String targetUid;
  final FirebaseService firebase;
  const _FollowButton({
    required this.currentUid,
    required this.targetUid,
    required this.firebase,
  });

  @override
  State<_FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<_FollowButton> {
  bool _isFollowing = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkFollowStatus();
  }

  Future<void> _checkFollowStatus() async {
    final data = await widget.firebase.getUserData(widget.currentUid);
    final following = List<String>.from(data?['following'] ?? []);
    if (mounted) {
      setState(() {
        _isFollowing = following.contains(widget.targetUid);
        _loading = false;
      });
    }
  }

  Future<void> _toggleFollow() async {
    setState(() => _loading = true);
    if (_isFollowing) {
      await widget.firebase.unfollowUser(widget.currentUid, widget.targetUid);
    } else {
      await widget.firebase.followUser(widget.currentUid, widget.targetUid);
    }
    setState(() {
      _isFollowing = !_isFollowing;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 36,
        child: Center(child: CircularProgressIndicator(color: Color(0xFF00C030), strokeWidth: 2)),
      );
    }
    return ElevatedButton.icon(
      onPressed: _toggleFollow,
      icon: Icon(_isFollowing ? Icons.person_remove : Icons.person_add, size: 16),
      label: Text(_isFollowing ? 'Unfollow' : 'Follow'),
      style: ElevatedButton.styleFrom(
        backgroundColor: _isFollowing ? const Color(0xFF2C3440) : const Color(0xFF00C030),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
    );
  }
}


class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18)),
        Text(label,
            style: GoogleFonts.outfit(
                color: Colors.grey, fontSize: 9, letterSpacing: 1)),
      ],
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _SliverTabBarDelegate(this.tabBar);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFF14181C),
      child: tabBar,
    );
  }

  @override double get maxExtent => tabBar.preferredSize.height;
  @override double get minExtent => tabBar.preferredSize.height;
  @override bool shouldRebuild(_SliverTabBarDelegate old) => false;
}

// ─── Activity Tab ──────────────────────────────────────────────────────────────
class _ActivityTab extends StatelessWidget {
  final String uid;
  final FirestoreService firestoreService;
  const _ActivityTab({required this.uid, required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DiaryEntry>>(
      stream: firestoreService.diaryStream(uid),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Center(child: Text('No activity yet.', style: TextStyle(color: Colors.grey)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.length,
          itemBuilder: (_, i) {
            final e = snap.data![i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: CachedNetworkImage(
                  imageUrl: e.moviePoster.isNotEmpty
                      ? 'https://image.tmdb.org/t/p/w200${e.moviePoster}'
                      : '',
                  width: 40, height: 60, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(width: 40, height: 60, color: const Color(0xFF2C3440)),
                ),
              ),
              title: Text(e.movieTitle, style: const TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Row(children: List.generate(5, (i) => Icon(
                i < e.rating.round() ? Icons.star : Icons.star_border,
                color: const Color(0xFF00C030), size: 12,
              ))),
              trailing: Text(
                '${e.watchedOn.day}/${e.watchedOn.month}/${e.watchedOn.year}',
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            );
          },
        );
      },
    );
  }
}

// ─── Films Tab ─────────────────────────────────────────────────────────────────
class _WatchedFilmsTab extends StatelessWidget {
  final String uid;
  final FirestoreService firestoreService;
  const _WatchedFilmsTab({required this.uid, required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DiaryEntry>>(
      stream: firestoreService.diaryStream(uid),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Center(child: Text('No films logged yet.', style: TextStyle(color: Colors.grey)));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, childAspectRatio: 0.65,
            crossAxisSpacing: 8, mainAxisSpacing: 8,
          ),
          itemCount: snap.data!.length,
          itemBuilder: (_, i) {
            final e = snap.data![i];
            return ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl: e.moviePoster.isNotEmpty
                    ? 'https://image.tmdb.org/t/p/w500${e.moviePoster}'
                    : '',
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) =>
                    Container(color: const Color(0xFF1F2932), child: const Icon(Icons.movie, color: Colors.grey)),
              ),
            );
          },
        );
      },
    );
  }
}

// ─── Reviews Tab ───────────────────────────────────────────────────────────────
class _ReviewsTab extends StatelessWidget {
  final String uid;
  final FirestoreService firestoreService;
  const _ReviewsTab({required this.uid, required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ReviewModel>>(
      future: firestoreService.getUserReviews(uid),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Center(child: Text('No reviews yet.', style: TextStyle(color: Colors.grey)));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.length,
          separatorBuilder: (_, __) => const Divider(color: Colors.white10),
          itemBuilder: (_, i) {
            final r = snap.data![i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: CachedNetworkImage(
                  imageUrl: r.moviePoster.isNotEmpty
                      ? 'https://image.tmdb.org/t/p/w200${r.moviePoster}'
                      : '',
                  width: 40, height: 60, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(width: 40, height: 60, color: const Color(0xFF2C3440)),
                ),
              ),
              title: Text(r.movieTitle, style: const TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: List.generate(5, (i) => Icon(
                    i < r.rating.round() ? Icons.star : Icons.star_border,
                    color: const Color(0xFF00C030), size: 12,
                  ))),
                  if (r.text.isNotEmpty)
                    Text(r.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white60, fontSize: 11)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ─── Lists Tab ─────────────────────────────────────────────────────────────────
class _ListsTab extends StatelessWidget {
  final String uid;
  final FirestoreService firestoreService;
  const _ListsTab({required this.uid, required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MovieList>>(
      future: firestoreService.getUserLists(uid),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Center(child: Text('No lists yet.', style: TextStyle(color: Colors.grey)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.length,
          itemBuilder: (_, i) {
            final list = snap.data![i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(list.title, style: const TextStyle(color: Colors.white)),
              subtitle: Text('${list.movies.length} films',
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white24),
            );
          },
        );
      },
    );
  }
}
