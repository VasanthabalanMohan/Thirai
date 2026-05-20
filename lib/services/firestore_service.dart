import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';
import '../models/community_model.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ═══════════════════════════════════════════════════════════════
  // REVIEWS
  // ═══════════════════════════════════════════════════════════════

  Future<void> addReview(ReviewModel review) async {
    final ref = _db.collection('reviews').doc();
    await ref.set(review.toMap());
    // increment user's review count
    await _db.collection('users').doc(review.authorId).update({
      'reviewCount': FieldValue.increment(1),
    });
  }

  Future<void> updateReview(String reviewId, ReviewModel review) async {
    await _db.collection('reviews').doc(reviewId).update(review.toMap());
  }

  Future<void> deleteReview(String reviewId, String authorId) async {
    await _db.collection('reviews').doc(reviewId).delete();
    await _db.collection('users').doc(authorId).update({
      'reviewCount': FieldValue.increment(-1),
    });
  }

  /// Reviews for a specific movie
  Stream<List<ReviewModel>> movieReviewsStream(int movieId) {
    return _db
        .collection('reviews')
        .where('movieId', isEqualTo: movieId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ReviewModel.fromMap(d.data(), d.id))
            .toList());
  }

  /// Global review feed (latest across all movies)
  Stream<List<ReviewModel>> globalReviewFeedStream({int limit = 30}) {
    return _db
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ReviewModel.fromMap(d.data(), d.id))
            .toList());
  }

  /// User's own reviews
  Future<List<ReviewModel>> getUserReviews(String userId) async {
    final snap = await _db
        .collection('reviews')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => ReviewModel.fromMap(d.data(), d.id))
        .toList();
  }

  Future<void> toggleLikeReview(String reviewId, String userId) async {
    final ref = _db.collection('reviews').doc(reviewId);
    final doc = await ref.get();
    final likedBy = List<String>.from(doc.data()?['likedBy'] ?? []);
    if (likedBy.contains(userId)) {
      await ref.update({'likedBy': FieldValue.arrayRemove([userId])});
    } else {
      await ref.update({'likedBy': FieldValue.arrayUnion([userId])});
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // WATCHLIST
  // ═══════════════════════════════════════════════════════════════

  Future<void> addToWatchlist(String userId, Map<String, dynamic> movie) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movie['id'].toString())
        .set(movie);
  }

  Future<void> removeFromWatchlist(String userId, int movieId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movieId.toString())
        .delete();
  }

  Future<bool> isInWatchlist(String userId, int movieId) async {
    final doc = await _db
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movieId.toString())
        .get();
    return doc.exists;
  }

  Stream<List<Map<String, dynamic>>> watchlistStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  // ═══════════════════════════════════════════════════════════════
  // LIKED MOVIES
  // ═══════════════════════════════════════════════════════════════

  Future<void> toggleLikeMovie(String userId, Map<String, dynamic> movie) async {
    final ref = _db
        .collection('users')
        .doc(userId)
        .collection('likes')
        .doc(movie['id'].toString());
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set(movie);
    }
  }

  Future<bool> isMovieLiked(String userId, int movieId) async {
    final doc = await _db
        .collection('users')
        .doc(userId)
        .collection('likes')
        .doc(movieId.toString())
        .get();
    return doc.exists;
  }

  // ═══════════════════════════════════════════════════════════════
  // DIARY
  // ═══════════════════════════════════════════════════════════════

  Future<void> addDiaryEntry(String userId, DiaryEntry entry) async {
    final ref = _db
        .collection('users')
        .doc(userId)
        .collection('diary')
        .doc();
    await ref.set(entry.toMap());
    // Increment film count
    await _db.collection('users').doc(userId).update({
      'filmCount': FieldValue.increment(1),
    });
  }

  Future<void> deleteDiaryEntry(String userId, String entryId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('diary')
        .doc(entryId)
        .delete();
    await _db.collection('users').doc(userId).update({
      'filmCount': FieldValue.increment(-1),
    });
  }

  Stream<List<DiaryEntry>> diaryStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('diary')
        .orderBy('watchedOn', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => DiaryEntry.fromMap(d.data(), d.id)).toList());
  }

  // ═══════════════════════════════════════════════════════════════
  // LISTS
  // ═══════════════════════════════════════════════════════════════

  Future<String> createList(MovieList list) async {
    final ref = _db.collection('lists').doc();
    await ref.set(list.toMap());
    await _db.collection('users').doc(list.ownerId).update({
      'listsCount': FieldValue.increment(1),
    });
    return ref.id;
  }

  Future<void> addMovieToList(
      String listId, Map<String, dynamic> movie) async {
    await _db.collection('lists').doc(listId).update({
      'movies': FieldValue.arrayUnion([movie]),
    });
  }

  Future<List<MovieList>> getUserLists(String userId) async {
    final snap = await _db
        .collection('lists')
        .where('ownerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => MovieList.fromMap(d.data(), d.id))
        .toList();
  }

  // ═══════════════════════════════════════════════════════════════
  // COMMUNITY CHAT
  // ═══════════════════════════════════════════════════════════════

  Stream<List<CommunityMessage>> communityMessagesStream(String genre) {
    return _db
        .collection('communities')
        .doc(genre.toLowerCase())
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .limitToLast(100)
        .snapshots()
        .map((s) => s.docs
            .map((d) => CommunityMessage.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> sendCommunityMessage(
      String genre, CommunityMessage msg) async {
    await _db
        .collection('communities')
        .doc(genre.toLowerCase())
        .collection('messages')
        .add(msg.toMap());

    // Update community metadata
    await _db
        .collection('communities')
        .doc(genre.toLowerCase())
        .set({
      'genre': genre,
      'lastMessage': msg.text,
      'lastMessageTime': Timestamp.fromDate(msg.timestamp),
      'lastSender': msg.senderName,
    }, SetOptions(merge: true));
  }

  Future<void> joinCommunity(String userId, String genre) async {
    await _db.collection('users').doc(userId).update({
      'joinedCommunities': FieldValue.arrayUnion([genre.toLowerCase()]),
    });
    await _db.collection('communities').doc(genre.toLowerCase()).set({
      'memberCount': FieldValue.increment(1),
      'genre': genre,
    }, SetOptions(merge: true));
  }

  Future<void> leaveCommunity(String userId, String genre) async {
    await _db.collection('users').doc(userId).update({
      'joinedCommunities': FieldValue.arrayRemove([genre.toLowerCase()]),
    });
    await _db.collection('communities').doc(genre.toLowerCase()).set({
      'memberCount': FieldValue.increment(-1),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> communityInfoStream(String genre) {
    return _db
        .collection('communities')
        .doc(genre.toLowerCase())
        .snapshots()
        .map((s) => s.data());
  }

  // ═══════════════════════════════════════════════════════════════
  // USER SEARCH
  // ═══════════════════════════════════════════════════════════════

  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return [];
    final snap = await _db
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: q)
        .where('username', isLessThan: '${q}z')
        .limit(20)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }
}

