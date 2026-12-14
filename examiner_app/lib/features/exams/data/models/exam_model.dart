import 'question_model.dart';

class ExamModel {
  final String id;
  final String categoryId;
  final String title;
  final DateTime date;
  final int durationMinutes;
  final bool showFinalScore;
  final int questionCount;
  final List<QuestionModel> questions;

  const ExamModel({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.date,
    required this.durationMinutes,
    required this.showFinalScore,
    this.questionCount = 0,
    this.questions = const [],
  });

  static DateTime _parseDate(dynamic value) {
    if (value is Map && value['_seconds'] is num) {
      return DateTime.fromMillisecondsSinceEpoch(
        (value['_seconds'] as num).toInt() * 1000,
      );
    }
    return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
  }

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    final questions = (json['questions'] as List<dynamic>?)
            ?.map(
              (item) => QuestionModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList() ??
        const <QuestionModel>[];

    return ExamModel(
      id: json['id']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      date: _parseDate(json['examDate']),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      showFinalScore: json['showFinalScore'] == true,
      questionCount:
          (json['questionCount'] as num?)?.toInt() ?? questions.length,
      questions: questions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'categoryId': categoryId,
      'examDate': date.toIso8601String(),
      'durationMinutes': durationMinutes,
      'showFinalScore': showFinalScore,
    };
  }

  ExamModel copyWith({
    String? title,
    String? categoryId,
    DateTime? date,
    int? durationMinutes,
    bool? showFinalScore,
    int? questionCount,
    List<QuestionModel>? questions,
  }) {
    return ExamModel(
      id: id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      date: date ?? this.date,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      showFinalScore: showFinalScore ?? this.showFinalScore,
      questionCount:
          questionCount ?? (questions?.length ?? this.questionCount),
      questions: questions ?? this.questions,
    );
  }
}