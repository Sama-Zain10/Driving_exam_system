
import 'package:flutter/foundation.dart';

import '../data/exams_repository.dart';
import '../models/exam_model.dart';

class ExamsProvider extends ChangeNotifier {
  ExamsProvider({ExamsRepository? repository})
      : _repository = repository ?? MockExamsRepository();

  final ExamsRepository _repository;

  List<ExamModel> _exams = [];
  DateTime? _selectedDate;
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get selectedDate => _selectedDate;
  bool get hasExams => _exams.isNotEmpty;

  List<ExamModel> get filteredExams {
    final date = _selectedDate;
    if (date == null) return _exams;

    return _exams.where((exam) {
      return exam.examDate.year == date.year &&
          exam.examDate.month == date.month &&
          exam.examDate.day == date.day;
    }).toList();
  }

  Future<void> loadExams(String categoryId) async {
    if (_isLoading || _isRefreshing) return;

    _isLoading = true;
    _error = null;
    _selectedDate = null;
    notifyListeners();

    try {
      _exams = await _repository.getExamsByCategory(categoryId);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshExams(String categoryId) async {
    if (_isLoading || _isRefreshing) return;

    _isRefreshing = true;

    try {
      final updatedExams =
          await _repository.getExamsByCategory(categoryId);

      _exams = updatedExams.map((updatedExam) {
        final oldExam = _exams.where(
          (exam) => exam.id == updatedExam.id,
        );

        if (oldExam.isEmpty) return updatedExam;

        return updatedExam.copyWith(
          alreadyTaken: oldExam.first.alreadyTaken ||
              updatedExam.alreadyTaken,
        );
      }).toList();

      _error = null;
    } catch (e) {
      if (_exams.isEmpty) {
        _error = e.toString();
      }
    }

    _isRefreshing = false;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void clearDate() {
    _selectedDate = null;
    notifyListeners();
  }

  void markAsTaken(String examId) {
    _exams = _exams
        .map((exam) =>
            exam.id == examId ? exam.copyWith(alreadyTaken: true) : exam)
        .toList();
    notifyListeners();
  }
}
