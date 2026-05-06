import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final int movieId;
  final String movieTitle;
  final String moviePoster;
  final String movieYear;
  final String authorId;
  final String authorName;
  final String authorPic;
  final double rating; // 0.5 to 5.0
  final String text;
  final bool containsSpoiler;
  final List<String> likedBy;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.moviePoster,
    required this.movieYear,
    required this.authorId,
    required this.authorName,
    this.authorPic = '',
    required this.rating,
    this.text = '',
    this.containsSpoiler = false,
    this.likedBy = const [],
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map, String docId) {
    return ReviewModel(
      id: docId,
      movieId: map['movieId'] ?? 0,
      movieTitle: map['movieTitle'] ?? '',
      moviePoster: map['moviePoster'] ?? '',
      movieYear: map['movieYear'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorPic: map['authorPic'] ?? '',
      rating: ((map['rating'] ?? 0) as num).toDouble(),
      text: map['text'] ?? '',
      containsSpoiler: map['containsSpoiler'] ?? false,
      likedBy: List<String>.from(map['likedBy'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'movieId': movieId,
      'movieTitle': movieTitle,
      'moviePoster': moviePoster,
      'movieYear': movieYear,
      'authorId': authorId,
      'authorName': authorName,
      'authorPic': authorPic,
      'rating': rating,
      'text': text,
      'containsSpoiler': containsSpoiler,
      'likedBy': likedBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  int get likeCount => likedBy.length;
}
