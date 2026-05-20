import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_services.dart';
import '../services/firestore_service.dart';
import '../models/movie_model.dart';
import 'movie_details_page.dart';
import 'profile_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _api = ApiService();
  final _firestore = FirestoreService();

  // Movie search
  final _movieCtrl = TextEditingController();
  List<Movie> _movieResults = [];
  bool _movieLoading = false;
  String _movieQuery = '';

  // User search
  final _userCtrl = TextEditingController();
  List<Map<String, dynamic>> _userResults = [];
  bool _userLoading = false;
  String _userQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _movieCtrl.dispose();
    _userCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchMovies(String q) async {
    setState(() { _movieQuery = q; _movieLoading = q.isNotEmpty; });
    if (q.isEmpty) { setState(() => _movieResults = []); return; }
    final res = await _api.searchMovies(q);
    if (mounted) setState(() { _movieResults = res; _movieLoading = false; });
  }

  Future<void> _searchUsers(String q) async {
    setState(() { _userQuery = q; _userLoading = q.isNotEmpty; });
    if (q.isEmpty) { setState(() => _userResults = []); return; }
    final res = await _firestore.searchUsers(q);
    if (mounted) setState(() { _userResults = res; _userLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF14181C),
        title: Text('SEARCH',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w800, letterSpacing: 2)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF00C030),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'MOVIES'),
            Tab(text: 'USERS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MoviesTab(
            ctrl: _movieCtrl,
            query: _movieQuery,
            results: _movieResults,
            loading: _movieLoading,
            onSearch: _searchMovies,
            api: _api,
          ),
          _UsersTab(
            ctrl: _userCtrl,
            query: _userQuery,
            results: _userResults,
            loading: _userLoading,
            onSearch: _searchUsers,
          ),
        ],
      ),
    );
  }
}

// ─── Movies Tab ────────────────────────────────────────────────────────────────
class _MoviesTab extends StatelessWidget {
  final TextEditingController ctrl;
  final String query;
  final List<Movie> results;
  final bool loading;
  final ValueChanged<String> onSearch;
  final ApiService api;
  const _MoviesTab({
    required this.ctrl, required this.query, required this.results,
    required this.loading, required this.onSearch, required this.api,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: ctrl,
            onChanged: onSearch,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search Tamil movies...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () { ctrl.clear(); onSearch(''); })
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
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF00C030)))
              : query.isEmpty
                  ? _BrowseMenu(api: api)
                  : results.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off, color: Colors.grey, size: 64),
                              const SizedBox(height: 12),
                              Text('No Tamil movies found for "$query"',
                                  style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        )
                      : _SearchResultsGrid(movies: results),
        ),
      ],
    );
  }
}

// ─── Users Tab ─────────────────────────────────────────────────────────────────
class _UsersTab extends StatelessWidget {
  final TextEditingController ctrl;
  final String query;
  final List<Map<String, dynamic>> results;
  final bool loading;
  final ValueChanged<String> onSearch;
  const _UsersTab({
    required this.ctrl, required this.query, required this.results,
    required this.loading, required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: ctrl,
            onChanged: onSearch,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search users by username...',
              prefixIcon: const Icon(Icons.person_search, color: Colors.grey),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () { ctrl.clear(); onSearch(''); })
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
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF00C030)))
              : query.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.group, color: Colors.grey, size: 64),
                          const SizedBox(height: 12),
                          Text('Search for Tamil movie fans',
                              style: GoogleFonts.outfit(color: Colors.grey, fontSize: 14)),
                        ],
                      ),
                    )
                  : results.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.person_search, color: Colors.grey, size: 64),
                              const SizedBox(height: 12),
                              Text('No users found for "$query"',
                                  style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: results.length,
                          separatorBuilder: (_, __) =>
                              const Divider(color: Colors.white10, height: 1),
                          itemBuilder: (_, i) {
                            final u = results[i];
                            final name = u['displayName'] ?? u['username'] ?? 'User';
                            final pic = u['profilePicUrl'] ?? '';
                            final uid = u['uid'] ?? '';
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(vertical: 6),
                              leading: CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFF2C3440),
                                backgroundImage: pic.isNotEmpty ? NetworkImage(pic) : null,
                                child: pic.isEmpty
                                    ? Text(
                                        name.toString().isNotEmpty
                                            ? name.toString()[0].toUpperCase()
                                            : 'U',
                                        style: GoogleFonts.outfit(
                                            color: const Color(0xFF00C030),
                                            fontWeight: FontWeight.bold),
                                      )
                                    : null,
                              ),
                              title: Text(name.toString(),
                                  style: GoogleFonts.outfit(
                                      color: Colors.white, fontWeight: FontWeight.w600)),
                              subtitle: Text('@${u['username'] ?? ''}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              trailing: const Icon(Icons.chevron_right, color: Colors.white24),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ProfilePage(userId: uid)),
                              ),
                            );
                          },
                        ),
        ),
      ],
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
                  bottom: 0, left: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    color: Colors.black.withValues(alpha: 0.7),
                    child: Text(
                      movie.title,
                      style: GoogleFonts.outfit(color: Colors.white, fontSize: 9),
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

        Text('GENRES',
            style: GoogleFonts.outfit(
                color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13)),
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
                  builder: (_) => _GenrePage(genreName: e.key, genreId: e.value),
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF2C3440)),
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
                color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13)),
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
            trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _SortedMoviesPage(title: item.$1, sortBy: item.$2),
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
      appBar: AppBar(
          title: Text(genreName, style: GoogleFonts.outfit(fontWeight: FontWeight.bold))),
      body: FutureBuilder<List<Movie>>(
        future: ApiService().fetchTamilMovies(genreId: genreId, sortBy: 'popularity.desc'),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00C030)));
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
      appBar: AppBar(
          title: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold))),
      body: FutureBuilder<List<Movie>>(
        future: ApiService().fetchTamilMovies(sortBy: sortBy),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00C030)));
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
