import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/leaderboard_service.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = LeaderboardService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboards'),
        centerTitle: true,
      ),
      body: StreamBuilder<List<LeaderboardEntry>>(
        stream: service.topUsers(limit: 100),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const _LoadingList();
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final entries = snap.data ?? [];
          if (entries.isEmpty) {
            return const Center(child: Text('No scores yet. Be the first!'));
          }

          final myUid = FirebaseAuth.instance.currentUser?.uid;

          return RefreshIndicator(
            onRefresh: () async {}, // stream auto-updates; no-op is fine
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: entries.length,
              separatorBuilder: (_, __) => const Divider(height: 0),
              itemBuilder: (context, index) {
                final e = entries[index];
                final rank = index + 1;
                final isMe = e.userId == myUid;

                return Container(
                  color: isMe ? Colors.amber.withOpacity(0.12) : null,
                  child: ListTile(
                    leading: _RankCircle(rank: rank),
                    title: Text(
                      e.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: isMe ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      'Last update: ${_friendlyTime(e.updatedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      e.score.toString(),
                      style: const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

String _friendlyTime(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

class _RankCircle extends StatelessWidget {
  final int rank;
  const _RankCircle({required this.rank});

  @override
  Widget build(BuildContext context) {
    Color? bg;
    switch (rank) {
      case 1:
        bg = const Color(0xFFFFD700); // gold
        break;
      case 2:
        bg = const Color(0xFFC0C0C0); // silver
        break;
      case 3:
        bg = const Color(0xFFCD7F32); // bronze
        break;
      default:
        bg = Theme.of(context).colorScheme.surfaceVariant;
    }

    return CircleAvatar(
      backgroundColor: bg,
      foregroundColor: Colors.black,
      child: Text('$rank'),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 8,
      itemBuilder: (context, index) => const ListTile(
        leading: CircleAvatar(),
        title: _ShimmerBox(width: 160),
        subtitle: _ShimmerBox(width: 100, height: 10),
        trailing: _ShimmerBox(width: 30, height: 20),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  const _ShimmerBox({this.width = 120, this.height = 14});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
