
class QuestionModel {
  final String id;
  final String text;
  final bool? correctAnswer;
  final int order;

  const QuestionModel({
    required this.id,
    required this.text,
    this.correctAnswer,
    this.order = 0,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id']?.toString() ?? '',
      text: (json['questionText'] ?? json['text'])?.toString() ?? '',
      correctAnswer: json['correctAnswer'] is bool
          ? json['correctAnswer'] as bool
          : null,
      order: int.tryParse(json['order']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questionText': text,
      if (correctAnswer != null) 'correctAnswer': correctAnswer,
      'order': order,
    };
  }
}
