import 'question_model.dart';

class ExamSessionData {
  final String sessionId;
  final DateTime deadline;
  final List<QuestionModel> questions;

  const ExamSessionData({
    required this.sessionId,
    required this.deadline,
    required this.questions,
  });
}