import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';
import '../models/community_model.dart';
import 'community_chat_page.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  static const List<Map<String, dynamic>> _communities = [
    {'genre': 'Action', 'icon': '🔥', 'color': 0xFFE53935, 'bg': 0xFF2D1B1B},
    {'genre': 'Comedy', 'icon': '😂', 'color': 0xFFFDD835, 'bg': 0xFF2D2A1B},
    {'genre': 'Drama', 'icon': '🎭', 'color': 0xFF1E88E5, 'bg': 0xFF1B1F2D},
    {'genre': 'Thriller', 'icon': '😱', 'color': 0xFF8E24AA, 'bg': 0xFF221B2D},
    {'genre': 'Romance', 'icon': '💕', 'color': 0xFFE91E63, 'bg': 0xFF2D1B24},
    {'genre': 'Horror', 'icon': '👻', 'color': 0xFF546E7A, 'bg': 0xFF1B2226},
    {'genre': 'Family', 'icon': '👨‍👩‍👧‍👦', 'color': 0xFF43A047, 'bg': 0xFF1B2D1E},
    {'genre': 'Crime', 'icon': '🕵️', 'color': 0xFF757575, 'bg': 0xFF1E1E1E},
    {'genre': 'Mystery', 'icon': '🔍', 'color': 0xFF00ACC1, 'bg': 0xFF1B2A2D},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text('COMMUNITIES',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800, letterSpacing: 2)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Join a genre community and chat with Tamil movie fans',
            style: GoogleFonts.outfit(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 4.5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: _communities.map((c) {
              return _CommunityCard(community: c);
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _CommunityCard extends StatelessWidget {
  final Map<String, dynamic> community;
  const _CommunityCard({required this.community});

  @override
  Widget build(BuildContext context) {
    final color = Color(community['color']);
    final bg = Color(community['bg']);
    final genre = community['genre'] as String;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<Map<String, dynamic>?>(
      stream: FirestoreService().communityInfoStream(genre),
      builder: (context, snap) {
        final info = snap.data;
        final memberCount = info?['memberCount'] ?? 0;
        final lastMsg = info?['lastMessage'] as String?;
        final lastSender = info?['lastSender'] as String?;

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CommunityChatPage(genre: genre, community: community),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Text(community['icon'],
                    style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(genre,
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          )),
                      if (lastMsg != null && lastSender != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          '$lastSender: $lastMsg',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$memberCount members',
                        style: TextStyle(color: color, fontSize: 10),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(Icons.chevron_right,
                        color: Colors.white24, size: 18),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
