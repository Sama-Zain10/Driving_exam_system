import 'question_model.dart';

class ExamSessionData {
  final String sessionId;
  final DateTime deadline;
  final List<QuestionModel> questions;

  /// Difference between the server clock and this device's clock.
  final Duration clockOffset;

  const ExamSessionData({
    required this.sessionId,
    required this.deadline,
    required this.questions,
    this.clockOffset = Duration.zero,
  });
}