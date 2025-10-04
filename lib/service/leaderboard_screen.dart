import 'package:flutter/material.dart';
import 'leaderboard_service.dart';

class LeaderboardScreen extends StatelessWidget {
  final String myUid;
  final LeaderboardService service = LeaderboardService();

  LeaderboardScreen({super.key, required this.myUid});

  String _friendlyTime(DateTime dt) {
    return "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}"; // simple format
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Leaderboard")),
      body: StreamBuilder<List<LeaderboardEntry>>(
        stream: service.topUsers(limit: 100),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final entries = snapshot.data!;
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final e = entries[index];
              final isMe = e.userId == myUid;

              return ListTile(
                leading: Text("#${index + 1}"),
                title: Text(
                  e.displayName,
                  style: TextStyle(
                    fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                    color: isMe ? Colors.blue : Colors.black,
                  ),
                ),
                subtitle: Text("Last update: ${_friendlyTime(e.updatedAt)}"),
                trailing: Text(
                  e.score.toString(),
                  style: TextStyle(
                    fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
