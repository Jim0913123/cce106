class QuizModel {
  final String id;
  final String question;
  final String option1;
  final String option2;
  final String option3;
  final String option4;
  final int correctIndex; // 1..4
  final String category;

  QuizModel({
    required this.id,
    required this.question,
    required this.option1,
    required this.option2,
    required this.option3,
    required this.option4,
    required this.correctIndex,
    required this.category,
  });

  factory QuizModel.fromMap(Map<String, dynamic> map, String id) {
    return QuizModel(
      id: id,
      question: map['question'] ?? '',
      option1: map['option1'] ?? '',
      option2: map['option2'] ?? '',
      option3: map['option3'] ?? '',
      option4: map['option4'] ?? '',
      correctIndex: (map['correctIndex'] is int)
          ? map['correctIndex']
          : int.tryParse(map['correctIndex']?.toString() ?? '') ?? 0,
      category: map['category'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'option1': option1,
      'option2': option2,
      'option3': option3,
      'option4': option4,
      'correctIndex': correctIndex,
      'category': category,
    };
  }
}
