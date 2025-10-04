import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardEntry {
  final String userId;
  final String displayName;
  final int score;
  final DateTime updatedAt;

  LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.score,
    required this.updatedAt,
  });

  factory LeaderboardEntry.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LeaderboardEntry(
      userId: doc.id,
      displayName: data['displayName'] ?? 'Unknown',
      score: data['score'] ?? 0,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class LeaderboardService {
  final _db = FirebaseFirestore.instance;

  Stream<List<LeaderboardEntry>> topUsers({int limit = 100}) {
    return _db
        .collection('leaderboard')
        .orderBy('score', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => LeaderboardEntry.fromDoc(d)).toList());
  }
}
