import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';
import '../models/community_model.dart';
import '../models/movie_model.dart';
import '../services/firestore_service.dart';
import 'movie_details_page.dart';

class ListsPage extends StatefulWidget {
  const ListsPage({super.key});

  @override
  State<ListsPage> createState() => _ListsPageState();
}

class _ListsPageState extends State<ListsPage> {
  final _firestore = FirestoreService();
  late String _uid;

  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  }

  void _showCreateListDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1F2932),
        title: Text('New List',
            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'List name',
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Description (optional)',
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              final user = FirebaseAuth.instance.currentUser!;
              await _firestore.createList(MovieList(
                id: '',
                title: titleCtrl.text.trim(),
                description: descCtrl.text.trim(),
                ownerId: _uid,
                ownerName: user.displayName ?? 'User',
                createdAt: DateTime.now(),
              ));
              if (!mounted) return;
              Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text('MY LISTS',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w800, letterSpacing: 2)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF00C030)),
            onPressed: _showCreateListDialog,
          ),
        ],
      ),
      body: _uid.isEmpty
          ? const Center(child: Text('Sign in to see your lists', style: TextStyle(color: Colors.grey)))
          : FutureBuilder<List<MovieList>>(
              future: _firestore.getUserLists(_uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF00C030)));
                }
                if (snap.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.list_alt, color: Colors.grey, size: 72),
                        const SizedBox(height: 16),
                        Text('No lists yet',
                            style: GoogleFonts.outfit(
                                color: Colors.grey, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('Create your first Tamil movie list!',
                            style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _showCreateListDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Create List'),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: snap.data!.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: Colors.white10, height: 24),
                  itemBuilder: (_, i) {
                    final list = snap.data![i];
                    return _ListCard(list: list);
                  },
                );
              },
            ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final MovieList list;
  const _ListCard({required this.list});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _ListDetailPage(list: list)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2932),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            // Poster preview stack
            SizedBox(
              width: 80,
              height: 60,
              child: list.movies.isEmpty
                  ? Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C3440),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.movie, color: Colors.grey),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: list.movies[0]['posterPath'] != null
                            ? 'https://image.tmdb.org/t/p/w200${list.movies[0]['posterPath']}'
                            : '',
                        width: 80,
                        height: 60,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                            color: const Color(0xFF2C3440),
                            child: const Icon(Icons.movie, color: Colors.grey)),
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(list.title,
                      style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                  if (list.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(list.description,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 6),
                  Text('${list.movies.length} films',
                      style: const TextStyle(
                          color: Color(0xFF00C030), fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white24),
          ],
        ),
      ),
    );
  }
}

class _ListDetailPage extends StatelessWidget {
  final MovieList list;
  const _ListDetailPage({required this.list});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text(list.title,
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF14181C),
      ),
      body: list.movies.isEmpty
          ? const Center(
              child: Text('No films in this list yet.',
                  style: TextStyle(color: Colors.grey)))
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.65,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: list.movies.length,
              itemBuilder: (_, i) {
                final m = list.movies[i];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: CachedNetworkImage(
                    imageUrl: m['posterPath'] != null
                        ? 'https://image.tmdb.org/t/p/w500${m['posterPath']}'
                        : '',
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                      color: const Color(0xFF1F2932),
                      child:
                          const Icon(Icons.movie, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
