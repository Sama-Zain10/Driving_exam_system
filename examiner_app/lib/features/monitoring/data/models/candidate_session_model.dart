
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

  const CandidateSession({
    required this.id,
    required this.name,
    required this.answered,
    required this.correct,
    required this.total,
    required this.remainingSeconds,
    required this.status,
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
  }) {
    return CandidateSession(
      id: id,
      name: name ?? this.name,
      answered: answered ?? this.answered,
      correct: correct ?? this.correct,
      total: total ?? this.total,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      status: status ?? this.status,
    );
  }
}
