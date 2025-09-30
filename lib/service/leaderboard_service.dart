import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardEntry {
  final String userId;
  final String displayName;
  final String? photoUrl;
  final int score;
  final DateTime updatedAt;

  LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.photoUrl,
    required this.score,
    required this.updatedAt,
  });

  factory LeaderboardEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return LeaderboardEntry(
      userId: doc.id,
      displayName: data['displayName'] ?? 'Anonymous',
      photoUrl: data['photoUrl'],
      score: (data['score'] ?? 0) as int,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'displayName': displayName,
        'photoUrl': photoUrl,
        'score': score,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}

class LeaderboardService {
  static const _collection = 'leaderboards';
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Stream top N users by score (desc). Defaults to 100.
  Stream<List<LeaderboardEntry>> topUsers({int limit = 100}) {
    return _db
        .collection(_collection)
        .orderBy('score', descending: true)
        .orderBy('updatedAt', descending: true)
        .limit(limit)
        .withConverter<Map<String, dynamic>>(
          fromFirestore: (snap, _) => snap.data() ?? {},
          toFirestore: (data, _) => data,
        )
        .snapshots()
        .map((snap) => snap.docs
            .map((d) =>
                LeaderboardEntry.fromDoc(d as DocumentSnapshot<Map<String, dynamic>>))
            .toList());
  }

  /// Get current user's score once (or 0 if none).
  Future<int> getMyScore() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return 0;
    final doc = await _db.collection(_collection).doc(uid).get();
    if (!doc.exists) return 0;
    return (doc.data()?['score'] ?? 0) as int;
  }

  /// Set/replace the user's score (e.g., best score).
  Future<void> setMyScore(int score) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not signed in');

    await _db.collection(_collection).doc(user.uid).set({
      'displayName': user.displayName ?? (user.email ?? 'Player'),
      'photoUrl': user.photoURL,
      'score': score,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Increment the user's score by [delta] (cumulative points).
  Future<void> incrementMyScore(int delta) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not signed in');

    final ref = _db.collection(_collection).doc(user.uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = (snap.data()?['score'] ?? 0) as int;
      tx.set(ref, {
        'displayName': user.displayName ?? (user.email ?? 'Player'),
        'photoUrl': user.photoURL,
        'score': current + delta,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }
}
