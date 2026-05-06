import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderPic;
  final String text;
  final DateTime timestamp;

  CommunityMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    this.senderPic = '',
    required this.text,
    required this.timestamp,
  });

  factory CommunityMessage.fromMap(Map<String, dynamic> map, String docId) {
    return CommunityMessage(
      id: docId,
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderPic: map['senderPic'] ?? '',
      text: map['text'] ?? '',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'senderPic': senderPic,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

class DiaryEntry {
  final String id;
  final int movieId;
  final String movieTitle;
  final String moviePoster;
  final String movieYear;
  final double rating;
  final DateTime watchedOn;
  final String reviewId; // optional link to review

  DiaryEntry({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.moviePoster,
    required this.movieYear,
    required this.rating,
    required this.watchedOn,
    this.reviewId = '',
  });

  factory DiaryEntry.fromMap(Map<String, dynamic> map, String docId) {
    return DiaryEntry(
      id: docId,
      movieId: map['movieId'] ?? 0,
      movieTitle: map['movieTitle'] ?? '',
      moviePoster: map['moviePoster'] ?? '',
      movieYear: map['movieYear'] ?? '',
      rating: ((map['rating'] ?? 0) as num).toDouble(),
      watchedOn: (map['watchedOn'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reviewId: map['reviewId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'movieId': movieId,
      'movieTitle': movieTitle,
      'moviePoster': moviePoster,
      'movieYear': movieYear,
      'rating': rating,
      'watchedOn': Timestamp.fromDate(watchedOn),
      'reviewId': reviewId,
    };
  }
}

class MovieList {
  final String id;
  final String title;
  final String description;
  final String ownerId;
  final String ownerName;
  final List<Map<String, dynamic>> movies; // [{id, title, poster}]
  final DateTime createdAt;

  MovieList({
    required this.id,
    required this.title,
    required this.description,
    required this.ownerId,
    required this.ownerName,
    this.movies = const [],
    required this.createdAt,
  });

  factory MovieList.fromMap(Map<String, dynamic> map, String docId) {
    return MovieList(
      id: docId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      movies: List<Map<String, dynamic>>.from(map['movies'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'movies': movies,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
