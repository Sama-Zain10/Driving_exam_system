
import 'package:flutter/foundation.dart';
import '../../data/models/exam_model.dart';
import '../../data/models/question_model.dart';

class ExamsProvider extends ChangeNotifier {
  final List<ExamModel> _exams = [];

  List<ExamModel> get exams => List.unmodifiable(_exams);

  List<ExamModel> examsOf(String categoryId) =>
      _exams.where((e) => e.categoryId == categoryId).toList();

  ExamModel? byId(String id) {
    for (final e in _exams) {
      if (e.id == id) return e;
    }
    return null;
  }

  void addExam({
    required String categoryId,
    required String title,
    required DateTime date,
    required int durationMinutes,
    required bool showFinalScore,
  }) {
    _exams.add(
      ExamModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        categoryId: categoryId,
        title: title,
        date: date,
        durationMinutes: durationMinutes,
        showFinalScore: showFinalScore,
      ),
    );

    notifyListeners();
  }

  void updateExam({
    required String id,
    required String title,
    required DateTime date,
    required int durationMinutes,
    required bool showFinalScore,
  }) {
    final index = _exams.indexWhere((exam) => exam.id == id);

    if (index == -1) return;

    _exams[index] = _exams[index].copyWith(
      title: title,
      date: date,
      durationMinutes: durationMinutes,
      showFinalScore: showFinalScore,
    );

    notifyListeners();
  }

  void removeExam(String id) {
    _exams.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void addQuestion(String examId, String text, bool correctAnswer) {
    final index = _exams.indexWhere((e) => e.id == examId);

    if (index == -1) return;

    final question = QuestionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text,
      correctAnswer: correctAnswer,
    );

    _exams[index] = _exams[index].copyWith(
      questions: [..._exams[index].questions, question],
    );

    notifyListeners();
  }

  void updateQuestion({
    required String examId,
    required String questionId,
    required String text,
    required bool correctAnswer,
  }) {
    final examIndex = _exams.indexWhere((e) => e.id == examId);

    if (examIndex == -1) return;

    final exam = _exams[examIndex];

    final questionIndex = exam.questions.indexWhere(
      (q) => q.id == questionId,
    );

    if (questionIndex == -1) return;

    final updatedQuestions = [...exam.questions];

    updatedQuestions[questionIndex] = QuestionModel(
      id: questionId,
      text: text,
      correctAnswer: correctAnswer,
    );

    _exams[examIndex] = exam.copyWith(
      questions: updatedQuestions,
    );

    notifyListeners();
  }

  void removeQuestion(String examId, String questionId) {
    final index = _exams.indexWhere((e) => e.id == examId);

    if (index == -1) return;

    _exams[index] = _exams[index].copyWith(
      questions: _exams[index]
          .questions
          .where((q) => q.id != questionId)
          .toList(),
    );

    notifyListeners();
  }
}
