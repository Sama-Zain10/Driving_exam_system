import '../../exams/models/exam_model.dart';
import '../models/exam_finish_response.dart';
import '../models/exam_session_data.dart';
import 'questions_mock_data.dart';

abstract class ExamSessionRepository {
  Future<ExamSessionData> startExam(ExamModel exam);

  Future<void> submitAnswer({
    required String sessionId,
    required String questionId,
    required bool answer,
    required int currentQuestion,
  });

  Future<ExamFinishResponse> finishExam(String sessionId);

  Future<ExamFinishResponse> leaveExam(String sessionId);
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
    required int currentQuestion,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _answers[questionId] = answer;
  }

  @override
  Future<ExamFinishResponse> finishExam(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    var correct = 0;
    _answers.forEach((questionId, answer) {
      if (QuestionsMockData.answerKey[questionId] == answer) correct++;
    });

    return ExamFinishResponse(
      score: _showScore ? correct : null,
      total: _showScore ? QuestionsMockData.questions.length : null,
    );
  }

  @override
  Future<ExamFinishResponse> leaveExam(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ExamFinishResponse(score: _showScore ? 0 : null);
  }
}