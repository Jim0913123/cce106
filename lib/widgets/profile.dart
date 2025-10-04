import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quizapp/auth/login_screen.dart';
import '../utility/image_path.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Login()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed: $e")),
      );
    }
  }

  void _openLeaderboard(BuildContext context) {
    Navigator.pushNamed(context, '/leaderboard');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      padding: const EdgeInsets.only(left: 20, top: 50, right: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF2a2b31),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile picture
          ClipRRect(
            borderRadius: BorderRadius.circular(60),
            child: Image.asset(
              ImagesPath.profile,
              height: 50,
              width: 50,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 30),

          // Username
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              'STUDENT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Spacer(),

          // Leaderboard button (trophy)
          IconButton(
            tooltip: 'Leaderboards',
            icon: const Icon(Icons.emoji_events_outlined, color: Colors.white),
            onPressed: () => _openLeaderboard(context),
          ),

          // Logout button
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
