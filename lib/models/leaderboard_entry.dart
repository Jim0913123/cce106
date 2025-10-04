class LeaderboardEntry {
  final String id;         // Firestore doc id
  final String userId;     // UID of the player
  final String displayName;
  final int score;
  final DateTime updatedAt;

  LeaderboardEntry({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.score,
    required this.updatedAt,
  });

  factory LeaderboardEntry.fromMap(String id, Map<String, dynamic> data) {
    return LeaderboardEntry(
      id: id,
      userId: data["userId"] ?? "",
      displayName: data["name"] ?? "Unknown",
      score: data["score"] ?? 0,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(data["timestamp"] ?? 0),
    );
  }
}
