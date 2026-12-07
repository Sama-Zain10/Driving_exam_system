import 'question_model.dart';

class ExamModel {
  final String id;
  final String categoryId;
  final String title;
  final DateTime date;
  final int durationMinutes;
  final bool showFinalScore;
  final List<QuestionModel> questions;

  const ExamModel({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.date,
    required this.durationMinutes,
    required this.showFinalScore,
    this.questions = const [],
  });

  ExamModel copyWith({
    String? title,
    DateTime? date,
    int? durationMinutes,
    bool? showFinalScore,
    List<QuestionModel>? questions,
  }) {
    return ExamModel(
      id: id,
      categoryId: categoryId,
      title: title ?? this.title,
      date: date ?? this.date,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      showFinalScore: showFinalScore ?? this.showFinalScore,
      questions: questions ?? this.questions,
    );
  }
}