import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';
import '../models/community_model.dart';

class DiaryPage extends StatelessWidget {
  const DiaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF14181C),
      appBar: AppBar(
        title: Text('FILM DIARY',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800, letterSpacing: 2)),
      ),
      body: uid.isEmpty
          ? const Center(child: Text('Sign in to view diary', style: TextStyle(color: Colors.grey)))
          : StreamBuilder<List<DiaryEntry>>(
              stream: FirestoreService().diaryStream(uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF00C030)));
                }
                if (snap.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.book_outlined, color: Colors.grey, size: 72),
                        const SizedBox(height: 16),
                        Text('Your diary is empty', style: GoogleFonts.outfit(color: Colors.grey, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text('Log a Tamil film to start your diary!', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  );
                }

                // Group by month/year
                final entries = snap.data!;
                final grouped = <String, List<DiaryEntry>>{};
                for (final e in entries) {
                  final key = '${_monthName(e.watchedOn.month)} ${e.watchedOn.year}';
                  grouped.putIfAbsent(key, () => []).add(e);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: grouped.length,
                  itemBuilder: (_, gi) {
                    final key = grouped.keys.elementAt(gi);
                    final monthEntries = grouped[key]!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12, top: 8),
                          child: Text(key,
                              style: GoogleFonts.outfit(
                                  color: const Color(0xFF00C030),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  letterSpacing: 1)),
                        ),
                        ...monthEntries.map((e) => _DiaryRow(
                            entry: e, uid: uid)),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                );
              },
            ),
    );
  }

  String _monthName(int month) => const [
        '', 'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ][month];
}

class _DiaryRow extends StatelessWidget {
  final DiaryEntry entry;
  final String uid;
  const _DiaryRow({required this.entry, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2932),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // Date box
          Container(
            width: 44,
            alignment: Alignment.center,
            child: Column(
              children: [
                Text(
                  entry.watchedOn.day.toString(),
                  style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800),
                ),
                Text(
                  _dayName(entry.watchedOn.weekday),
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CachedNetworkImage(
              imageUrl: entry.moviePoster.isNotEmpty
                  ? 'https://image.tmdb.org/t/p/w200${entry.moviePoster}'
                  : '',
              width: 40,
              height: 60,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                  width: 40, height: 60, color: const Color(0xFF2C3440),
                  child: const Icon(Icons.movie, color: Colors.grey, size: 16)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.movieTitle,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                const SizedBox(height: 2),
                Text(entry.movieYear,
                    style:
                        const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < entry.rating.round()
                          ? Icons.star
                          : Icons.star_border,
                      color: const Color(0xFF00C030),
                      size: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: Colors.white24, size: 18),
            onPressed: () => FirestoreService()
                .deleteDiaryEntry(uid, entry.id),
          ),
        ],
      ),
    );
  }

  String _dayName(int weekday) => const [
        '', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'
      ][weekday];
}
