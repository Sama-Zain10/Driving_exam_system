import '../../exams/models/exam_model.dart';
import '../models/exam_session_data.dart';
import 'questions_mock_data.dart';

abstract class ExamSessionRepository {
  Future<ExamSessionData> startExam(ExamModel exam);

  Future<void> submitAnswer({
    required String sessionId,
    required String questionId,
    required bool answer,
  });

  Future<({int? score, int total})> finishExam(String sessionId);

  Future<void> leaveExam(String sessionId);
}

class MockExamSessionRepository implements ExamSessionRepository {
  final Map<String, bool> _answers = {};
  bool _showScore = true;

  @override
  Future<ExamSessionData> startExam(ExamModel exam) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _answers.clear();
    _showScore = exam.showFinalScore;

    return ExamSessionData(
      sessionId: 'session-${exam.id}',
      deadline: DateTime.now().add(Duration(minutes: exam.durationMinutes)),
      questions: QuestionsMockData.questions,
    );
  }

  @override
  Future<void> submitAnswer({
    required String sessionId,
    required String questionId,
    required bool answer,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _answers[questionId] = answer;
  }

  @override
  Future<({int? score, int total})> finishExam(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    var correct = 0;
    _answers.forEach((questionId, answer) {
      if (QuestionsMockData.answerKey[questionId] == answer) correct++;
    });

    return (
      score: _showScore ? correct : null,
      total: QuestionsMockData.questions.length,
    );
  }

  @override
  Future<void> leaveExam(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}