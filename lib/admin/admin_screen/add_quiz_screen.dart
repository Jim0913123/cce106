import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
// ✅ Make sure this is your login screen file
import 'package:quizapp/auth/login_screen.dart';
import 'package:random_string/random_string.dart';
import 'package:quizapp/models/quiz.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddQuizScreen extends StatefulWidget {
  const AddQuizScreen({super.key});

  @override
  State<AddQuizScreen> createState() => _AddQuizScreenState();
}

final TextEditingController questionTEController = TextEditingController();
final TextEditingController option1TEController = TextEditingController();
final TextEditingController option2TEController = TextEditingController();
final TextEditingController option3TEController = TextEditingController();
final TextEditingController option4TEController = TextEditingController();

final List<String> quizItem = [
  'Python',
  'Dart',
  'Java',
  'Javascript',
  'Php',
  'Swift'
];

class _AddQuizScreenState extends State<AddQuizScreen> {
  String? value; // category
  int? correctIndex; // 1–4

  // ✅ Logout function
  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      // Replace current screen with Login
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Login()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed: $e")),
      );
    }
  }

  uploadItem() async {
    if (questionTEController.text.isNotEmpty &&
        option1TEController.text.isNotEmpty &&
        option2TEController.text.isNotEmpty &&
        option3TEController.text.isNotEmpty &&
        option4TEController.text.isNotEmpty &&
        correctIndex != null &&
        value != null) {
      String addId = randomAlphaNumeric(10);

      final quiz = QuizModel(
        id: addId,
        question: questionTEController.text,
        option1: option1TEController.text,
        option2: option2TEController.text,
        option3: option3TEController.text,
        option4: option4TEController.text,
        correctIndex: correctIndex!,
        category: value!,
      );

      await FirebaseFirestore.instance
          .collection("Quiz")
          .doc(addId)
          .set(quiz.toMap());

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          "Quiz has been Added!!",
          style: TextStyle(fontSize: 20),
        ),
      ));

      // clear inputs
      questionTEController.clear();
      option1TEController.clear();
      option2TEController.clear();
      option3TEController.clear();
      option4TEController.clear();
      setState(() {
        correctIndex = null;
        value = null;
      });
    }
  }

  Widget _buildOptionField({
    required String label,
    required TextEditingController controller,
    required int index,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              color: Colors.black87, fontSize: 20, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(15)),
                child: TextFormField(
                  controller: controller,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter $label",
                    hintStyle: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            Radio<int>(
              value: index,
              groupValue: correctIndex,
              onChanged: (val) {
                setState(() {
                  correctIndex = val;
                });
              },
            ),
            const Text("Correct")
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // 🚫 disables physical back button & swipe
      child: Scaffold(
        appBar: AppBar(
  automaticallyImplyLeading: false,
  backgroundColor: Colors.white,         // ✅ force visible background
  foregroundColor: Colors.black,         // ✅ title & default icon color
  centerTitle: true,
  title: const Text(
    "Add Quiz",
    style: TextStyle(
      color: Colors.black,
      fontSize: 30,
      fontWeight: FontWeight.bold,
    ),
  ),
  actions: [
    IconButton(
      tooltip: 'Leaderboard',
      icon: const Icon(Icons.emoji_events_outlined),
      onPressed: () => Navigator.pushNamed(context, '/leaderboard'),
    ),
    IconButton(
      tooltip: 'Logout',
      icon: const Icon(Icons.logout),
      onPressed: () => _logout(context),
    ),
    const SizedBox(width: 8),            // ✅ breathing room on the right
  ],
),
        body: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.only(
                top: 20, left: 20, right: 20, bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Enter Question",
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 20),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(15)),
                  child: TextFormField(
                    controller: questionTEController,
                    decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Enter Question",
                        hintStyle: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 20),
                _buildOptionField(
                    label: "Option 1", controller: option1TEController, index: 1),
                _buildOptionField(
                    label: "Option 2", controller: option2TEController, index: 2),
                _buildOptionField(
                    label: "Option 3", controller: option3TEController, index: 3),
                _buildOptionField(
                    label: "Option 4", controller: option4TEController, index: 4),
                const Text(
                  "Select Category",
                  style: TextStyle(
                      color: Colors.black87,
                      fontSize: 20,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(15)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      items: quizItem
                          .map((item) => DropdownMenuItem(
                                value: item,
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                      fontSize: 18, color: Colors.black),
                                ),
                              ))
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          value = v;
                        });
                      },
                      dropdownColor: Colors.white,
                      hint: const Text(
                        "Select Category",
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w600),
                      ),
                      iconSize: 36,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: Colors.black,
                      ),
                      value: value,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: uploadItem,
                  child: Center(
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(10)),
                        width: 150,
                        child: const Center(
                          child: Text(
                            "Add",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
