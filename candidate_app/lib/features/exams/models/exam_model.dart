enum ExamStatus {
  available,
  full,
  inProgress,
  completed,
  abandoned,
  expired,
  unavailable,
}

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

  /// Sent by getCandidateExams for the logged-in candidate:
  /// available, inProgress, completed, abandoned, expired or unavailable.
  final String? candidateStatus;

  /// Only present while the exam is in progress.
  final String? sessionId;
  final int? currentQuestion;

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
    this.candidateStatus,
    this.sessionId,
    this.currentQuestion,
  });

  ExamStatus get status {
    switch (candidateStatus) {
      case 'inProgress':
        return ExamStatus.inProgress;
      case 'completed':
        return ExamStatus.completed;
      case 'abandoned':
        return ExamStatus.abandoned;
      case 'expired':
        return ExamStatus.expired;
      case 'unavailable':
        return ExamStatus.unavailable;
    }
    if (alreadyTaken) return ExamStatus.completed;
    if (activeCandidates >= maxActiveCandidates) return ExamStatus.full;
    return ExamStatus.available;
  }

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    final session = json['session'];

    return ExamModel(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      title: json['title'] as String,
      examDate: _parseDate(json['examDate']),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      showFinalScore: json['showFinalScore'] as bool,
      questionCount: (json['questionCount'] as num?)?.toInt(),
      activeCandidates: (json['activeCandidates'] as num?)?.toInt() ?? 0,
      alreadyTaken: (json['alreadyTaken'] as bool?) ?? false,
      candidateStatus: json['candidateStatus'] as String?,
      sessionId: session is Map ? session['sessionId'] as String? : null,
      currentQuestion: session is Map
          ? (session['currentQuestion'] as num?)?.toInt()
          : null,
    );
  }

  /// The backend may send an ISO string or a Firestore Timestamp object.
  static DateTime _parseDate(dynamic value) {
    if (value is String) return DateTime.parse(value);

    if (value is Map) {
      final seconds = value['_seconds'] ?? value['seconds'];
      if (seconds is int) {
        return DateTime.fromMillisecondsSinceEpoch(
          seconds * 1000,
          isUtc: true,
        );
      }
    }

    throw FormatException('Unsupported exam date: $value');
  }

  ExamModel copyWith({bool? alreadyTaken}) {
    return ExamModel(
      id: id,
      categoryId: categoryId,
      title: title,
      examDate: examDate,
      durationMinutes: durationMinutes,
      showFinalScore: showFinalScore,
      questionCount: questionCount,
      activeCandidates: activeCandidates,
      alreadyTaken: alreadyTaken ?? this.alreadyTaken,
      candidateStatus: candidateStatus,
      sessionId: sessionId,
      currentQuestion: currentQuestion,
    );
  }

  /// Used right after the candidate ends an exam, before the list is refreshed.
  ExamModel withCandidateStatus(String status) {
    return ExamModel(
      id: id,
      categoryId: categoryId,
      title: title,
      examDate: examDate,
      durationMinutes: durationMinutes,
      showFinalScore: showFinalScore,
      questionCount: questionCount,
      activeCandidates: activeCandidates,
      alreadyTaken: alreadyTaken,
      candidateStatus: status,
    );
  }
}