import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Auth State ──────────────────────────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  // ─── Sign Up ─────────────────────────────────────────────────────────────────
  Future<String?> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      // Check username uniqueness
      final existing = await _db
          .collection('users')
          .where('username', isEqualTo: username.toLowerCase())
          .get();
      if (existing.docs.isNotEmpty) {
        return "Username already taken";
      }

      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;
      await cred.user!.updateDisplayName(username);

      // Create user document in Firestore
      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'username': username.toLowerCase(),
        'displayName': username,
        'email': email,
        'bio': '',
        'profilePicUrl': '',
        'filmCount': 0,
        'reviewCount': 0,
        'listsCount': 0,
        'followers': [],
        'following': [],
        'joinedCommunities': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null; // null = success
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Sign up failed";
    }
  }

  // ─── Sign In ─────────────────────────────────────────────────────────────────
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Sign in failed";
    }
  }

  // ─── Sign Out ────────────────────────────────────────────────────────────────
  Future<void> signOut() => _auth.signOut();

  // ─── Get User Data ────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  Stream<Map<String, dynamic>?> userStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((s) => s.data());
  }

  // ─── Update Profile ───────────────────────────────────────────────────────────
  Future<void> updateProfile(
      String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  // ─── Follow / Unfollow ────────────────────────────────────────────────────────
  Future<void> followUser(String currentUid, String targetUid) async {
    final batch = _db.batch();
    batch.update(_db.collection('users').doc(currentUid), {
      'following': FieldValue.arrayUnion([targetUid]),
    });
    batch.update(_db.collection('users').doc(targetUid), {
      'followers': FieldValue.arrayUnion([currentUid]),
    });
    await batch.commit();
  }

  Future<void> unfollowUser(String currentUid, String targetUid) async {
    final batch = _db.batch();
    batch.update(_db.collection('users').doc(currentUid), {
      'following': FieldValue.arrayRemove([targetUid]),
    });
    batch.update(_db.collection('users').doc(targetUid), {
      'followers': FieldValue.arrayRemove([currentUid]),
    });
    await batch.commit();
  }
}
