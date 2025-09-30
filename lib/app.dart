import 'package:flutter/material.dart';
import 'package:quizapp/auth/login_screen.dart';
// ignore: unused_import
import 'package:quizapp/main.dart';

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return  const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Login(),
    );
  }
}
