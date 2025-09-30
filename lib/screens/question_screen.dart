import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/quiz.dart';

class QuestionScreen extends StatefulWidget {
  final String category;
  const QuestionScreen({Key? key, required this.category}) : super(key: key);

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int score = 0;

  /// track which option the user selected for each question (questionIndex -> optionIndex)
  final Map<int, int> selectedOption = {};

  /// track which questions have been revealed (i.e. answered)
  final Set<int> revealed = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.category} Quiz"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("Quiz")
            .where("category", isEqualTo: widget.category)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No quizzes available."));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final quiz = QuizModel.fromMap(
                docs[index].data() as Map<String, dynamic>,
                docs[index].id,
              );

              final options = [
                quiz.option1,
                quiz.option2,
                quiz.option3,
                quiz.option4,
              ];

              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz.question, // show the question instead of image
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Choose the correct answer:",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(options.length, (i) {
                        final optIndex = i + 1; // 1..4
                        final isSelected = selectedOption[index] == optIndex;
                        final isRevealed = revealed.contains(index);
                        Color borderColor = Colors.blueAccent;

                        if (isRevealed) {
                          if (optIndex == quiz.correctIndex) {
                            borderColor = Colors.green;
                          } else if (isSelected && optIndex != quiz.correctIndex) {
                            borderColor = Colors.red;
                          } else {
                            borderColor = Colors.grey;
                          }
                        }

                        return GestureDetector(
                          onTap: () {
                            if (revealed.contains(index)) return;

                            setState(() {
                              selectedOption[index] = optIndex;
                              revealed.add(index);
                              if (optIndex == quiz.correctIndex) {
                                score++;
                              }
                            });

                            final isCorrect = optIndex == quiz.correctIndex;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text(isCorrect ? "Correct!" : "Wrong!"),
                                backgroundColor:
                                    isCorrect ? Colors.green : Colors.red,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border.all(color: borderColor, width: 1.5),
                              borderRadius: BorderRadius.circular(8),
                              color: isRevealed && optIndex == quiz.correctIndex
                                  ? Colors.green.withOpacity(0.12)
                                  : Colors.white,
                            ),
                            child: Row(
                              children: [
                                Expanded(child: Text(options[i])),
                                if (isRevealed)
                                  if (optIndex == quiz.correctIndex)
                                    const Icon(Icons.check_circle,
                                        color: Colors.green)
                                  else if (isSelected)
                                    const Icon(Icons.cancel,
                                        color: Colors.red),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "Score: $score",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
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
