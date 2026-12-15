enum CandidateStatus {
  inProgress,
  finished,
  disconnected,
}

class CandidateSession {
  final String id;
  final String name;
  final int answered;
  final int correct;
  final int total;
  final int remainingSeconds;
  final CandidateStatus status;
  final int? score;
  final int? timeTakenSeconds;
  final String rawStatus;

  const CandidateSession({
    required this.id,
    required this.name,
    required this.answered,
    required this.correct,
    required this.total,
    required this.remainingSeconds,
    required this.status,
    this.score,
    this.timeTakenSeconds,
    this.rawStatus = '',
  });

  double get progress {
    if (total <= 0) return 0;
    return (answered / total).clamp(0.0, 1.0);
  }

  double get scorePercentage {
    if (answered <= 0) return 0;
    return (correct / answered).clamp(0.0, 1.0);
  }

  CandidateSession copyWith({
    String? name,
    int? answered,
    int? correct,
    int? total,
    int? remainingSeconds,
    CandidateStatus? status,
    int? score,
    int? timeTakenSeconds,
    String? rawStatus,
  }) {
    return CandidateSession(
      id: id,
      name: name ?? this.name,
      answered: answered ?? this.answered,
      correct: correct ?? this.correct,
      total: total ?? this.total,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      status: status ?? this.status,
      score: score ?? this.score,
      timeTakenSeconds: timeTakenSeconds ?? this.timeTakenSeconds,
      rawStatus: rawStatus ?? this.rawStatus,
    );
  }
}