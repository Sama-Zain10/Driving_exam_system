class ExamFinishResponse {
  final int? score; // null when the examiner hides the final score
  final int? total;
  final int? timeTakenSeconds;
  final bool expired;

  const ExamFinishResponse({
    this.score,
    this.total,
    this.timeTakenSeconds,
    this.expired = false,
  });
}