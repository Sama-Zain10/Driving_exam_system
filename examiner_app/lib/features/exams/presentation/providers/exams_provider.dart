
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_service.dart';
import '../../data/models/exam_model.dart';
import '../../data/models/question_model.dart';

class ExamsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  final List<ExamModel> _exams = [];

  List<ExamModel> get exams => List.unmodifiable(_exams);

  bool isLoading = false;
  String? errorMessage;

  List<ExamModel> examsOf(String categoryId) {
    return _exams.where((e) => e.categoryId == categoryId).toList();
  }

  ExamModel? byId(String id) {
    for (final exam in _exams) {
      if (exam.id == id) return exam;
    }
    return null;
  }

  // ==================== LOAD EXAMS ====================

  Future<void> loadExams({String? categoryId}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _apiService.getExams(categoryId: categoryId);

      _exams
        ..clear()
        ..addAll(data.map((json) => ExamModel.fromJson(json)));
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ==================== CREATE EXAM ====================

  Future<void> addExam({
    required String categoryId,
    required String title,
    required DateTime date,
    required int durationMinutes,
    required bool showFinalScore,
  }) async {
    final examId = await _apiService.createExam(
      title: title,
      categoryId: categoryId,
      examDate: date,
      durationMinutes: durationMinutes,
      showFinalScore: showFinalScore,
    );

    _exams.add(
      ExamModel(
        id: examId,
        categoryId: categoryId,
        title: title,
        date: date,
        durationMinutes: durationMinutes,
        showFinalScore: showFinalScore,
      ),
    );

    notifyListeners();
  }

  // ==================== UPDATE EXAM ====================

  Future<void> updateExam({
    required String id,
    required String title,
    required DateTime date,
    required int durationMinutes,
    required bool showFinalScore,
  }) async {
    final index = _exams.indexWhere((exam) => exam.id == id);

    if (index == -1) {
      throw StateError('Exam not found');
    }

    await _apiService.updateExam(
      examId: id,
      title: title,
      examDate: date,
      durationMinutes: durationMinutes,
      showFinalScore: showFinalScore,
    );

    _exams[index] = _exams[index].copyWith(
      title: title,
      date: date,
      durationMinutes: durationMinutes,
      showFinalScore: showFinalScore,
    );

    notifyListeners();
  }

  // ==================== DELETE EXAM ====================

  Future<void> removeExam(String id) async {
    await _apiService.deleteExam(id);

    _exams.removeWhere((exam) => exam.id == id);

    notifyListeners();
  }

  // ==================== LOAD QUESTIONS ====================

  Future<void> loadQuestions(String examId) async {
    final examIndex = _exams.indexWhere(
      (exam) => exam.id == examId,
    );

    if (examIndex == -1) {
      throw StateError('Exam not found');
    }

    final data = await _apiService.getQuestions(examId);

    final questions = data
        .map<QuestionModel>((json) => QuestionModel.fromJson(json))
        .toList();

    _exams[examIndex] = _exams[examIndex].copyWith(
      questions: questions,
    );

    notifyListeners();
  }

  // ==================== ADD QUESTION ====================

  Future<void> addQuestion(
    String examId,
    String text,
    bool correctAnswer,
  ) async {
    final examIndex = _exams.indexWhere(
      (exam) => exam.id == examId,
    );

    if (examIndex == -1) {
      throw StateError('Exam not found');
    }

    final exam = _exams[examIndex];

    final nextOrder = exam.questions.length + 1;

    final questionId = await _apiService.addQuestion(
      examId: examId,
      questionText: text,
      correctAnswer: correctAnswer,
      order: nextOrder,
    );

    final question = QuestionModel(
      id: questionId,
      text: text,
      correctAnswer: correctAnswer,
      order: nextOrder,
    );

    _exams[examIndex] = exam.copyWith(
      questions: [
        ...exam.questions,
        question,
      ],
    );

    notifyListeners();
  }

  // ==================== UPDATE QUESTION ====================

  Future<void> updateQuestion({
    required String examId,
    required String questionId,
    required String text,
    required bool correctAnswer,
  }) async {
    final examIndex = _exams.indexWhere(
      (exam) => exam.id == examId,
    );

    if (examIndex == -1) {
      throw StateError('Exam not found');
    }

    final exam = _exams[examIndex];

    final questionIndex = exam.questions.indexWhere(
      (question) => question.id == questionId,
    );

    if (questionIndex == -1) {
      throw StateError('Question not found');
    }

    final oldQuestion = exam.questions[questionIndex];

    await _apiService.updateQuestion(
      examId: examId,
      questionId: questionId,
      questionText: text,
      correctAnswer: correctAnswer,
      order: oldQuestion.order,
    );

    final updatedQuestions = [...exam.questions];

    updatedQuestions[questionIndex] = QuestionModel(
      id: questionId,
      text: text,
      correctAnswer: correctAnswer,
      order: oldQuestion.order,
    );

    _exams[examIndex] = exam.copyWith(
      questions: updatedQuestions,
    );

    notifyListeners();
  }

  // ==================== DELETE QUESTION ====================

  Future<void> removeQuestion(
    String examId,
    String questionId,
  ) async {
    final examIndex = _exams.indexWhere(
      (exam) => exam.id == examId,
    );

    if (examIndex == -1) {
      throw StateError('Exam not found');
    }

    await _apiService.deleteQuestion(
      examId: examId,
      questionId: questionId,
    );

    final exam = _exams[examIndex];

    final updatedQuestions = exam.questions
        .where((question) => question.id != questionId)
        .toList();

    _exams[examIndex] = exam.copyWith(
      questions: updatedQuestions,
    );

    notifyListeners();
  }
}
