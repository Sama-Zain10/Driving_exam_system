import 'package:flutter/foundation.dart';
import '../../data/models/exam_model.dart';
import '../../data/models/question_model.dart';

class ExamsProvider extends ChangeNotifier {
  final List<ExamModel> _exams = [];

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
    _exams.add(ExamModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      categoryId: categoryId,
      title: title,
      date: date,
      durationMinutes: durationMinutes,
      showFinalScore: showFinalScore,
    ));
    notifyListeners();
  }

  void removeExam(String id) {
    _exams.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void addQuestion(String examId, String text, bool correctAnswer) {
    final i = _exams.indexWhere((e) => e.id == examId);
    if (i == -1) return;
    final q = QuestionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text,
      correctAnswer: correctAnswer,
    );
    _exams[i] = _exams[i].copyWith(questions: [..._exams[i].questions, q]);
    notifyListeners();
  }

  void removeQuestion(String examId, String questionId) {
    final i = _exams.indexWhere((e) => e.id == examId);
    if (i == -1) return;
    _exams[i] = _exams[i].copyWith(
      questions:
          _exams[i].questions.where((q) => q.id != questionId).toList(),
    );
    notifyListeners();
  }
}