class QuestionModel {
  final String id;
  final String text;

  const QuestionModel({required this.id, required this.text});

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      text: json['questionText'] as String,
    );
  }
}