enum ExamOutcome { finished, timeUp, left }

class ExamResult {
  final ExamOutcome outcome;
  final int? score; // null when the examiner hides the final score
  final int totalQuestions;
  final Duration timeTaken;

  const ExamResult({
    required this.outcome,
    required this.score,
    required this.totalQuestions,
    required this.timeTaken,
  });
}