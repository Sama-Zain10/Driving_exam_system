class QuestionModel {
  final String id;
  final String text;
  final bool correctAnswer; // true = True, false = False

  const QuestionModel({
    required this.id,
    required this.text,
    required this.correctAnswer,
  });
}