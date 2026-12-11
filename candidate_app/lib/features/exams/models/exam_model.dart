enum ExamStatus { available, full, completed }

class ExamModel {
  static const int maxActiveCandidates = 2;

  final String id;
  final String categoryId;
  final String title;
  final DateTime examDate;
  final int durationMinutes;
  final bool showFinalScore;
  final int? questionCount;
  final int activeCandidates;
  final bool alreadyTaken;

  const ExamModel({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.examDate,
    required this.durationMinutes,
    required this.showFinalScore,
    this.questionCount,
    this.activeCandidates = 0,
    this.alreadyTaken = false,
  });

  ExamStatus get status {
    if (alreadyTaken) return ExamStatus.completed;
    if (activeCandidates >= maxActiveCandidates) return ExamStatus.full;
    return ExamStatus.available;
  }

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      title: json['title'] as String,
      examDate: DateTime.parse(json['examDate'] as String),
      durationMinutes: json['durationMinutes'] as int,
      showFinalScore: json['showFinalScore'] as bool,
      questionCount: json['questionCount'] as int?,
      activeCandidates: (json['activeCandidates'] as int?) ?? 0,
      alreadyTaken: (json['alreadyTaken'] as bool?) ?? false,
    );
  }

  ExamModel copyWith({
  String? id,
  String? categoryId,
  String? title,
  DateTime? examDate,
  int? durationMinutes,
  bool? showFinalScore,
  int? questionCount,
  int? activeCandidates,
  bool? alreadyTaken,
}) {
  return ExamModel(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    title: title ?? this.title,
    examDate: examDate ?? this.examDate,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    showFinalScore: showFinalScore ?? this.showFinalScore,
    questionCount: questionCount ?? this.questionCount,
    activeCandidates: activeCandidates ?? this.activeCandidates,
    alreadyTaken: alreadyTaken ?? this.alreadyTaken,
  );
}

}