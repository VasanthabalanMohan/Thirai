class UserModel {
  final String uid;
  final String username;
  final String email;
  final String bio;
  final String profilePicUrl;
  final int filmCount;
  final int reviewCount;
  final int listsCount;
  final List<String> followers;
  final List<String> following;
  final List<String> joinedCommunities;

  UserModel({
    required this.uid,
    required this.username,
    required this.email,
    this.bio = '',
    this.profilePicUrl = '',
    this.filmCount = 0,
    this.reviewCount = 0,
    this.listsCount = 0,
    this.followers = const [],
    this.following = const [],
    this.joinedCommunities = const [],
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      bio: map['bio'] ?? '',
      profilePicUrl: map['profilePicUrl'] ?? '',
      filmCount: map['filmCount'] ?? 0,
      reviewCount: map['reviewCount'] ?? 0,
      listsCount: map['listsCount'] ?? 0,
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      joinedCommunities: List<String>.from(map['joinedCommunities'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'bio': bio,
      'profilePicUrl': profilePicUrl,
      'filmCount': filmCount,
      'reviewCount': reviewCount,
      'listsCount': listsCount,
      'followers': followers,
      'following': following,
      'joinedCommunities': joinedCommunities,
    };
  }

  UserModel copyWith({
    String? bio,
    String? profilePicUrl,
    int? filmCount,
    int? reviewCount,
    int? listsCount,
    List<String>? followers,
    List<String>? following,
    List<String>? joinedCommunities,
  }) {
    return UserModel(
      uid: uid,
      username: username,
      email: email,
      bio: bio ?? this.bio,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      filmCount: filmCount ?? this.filmCount,
      reviewCount: reviewCount ?? this.reviewCount,
      listsCount: listsCount ?? this.listsCount,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      joinedCommunities: joinedCommunities ?? this.joinedCommunities,
    );
  }
}
