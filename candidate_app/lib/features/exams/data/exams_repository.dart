import '../models/exam_model.dart';
import 'exams_mock_data.dart';

abstract class ExamsRepository {
  Future<List<ExamModel>> getExamsByCategory(String categoryId);
}

class MockExamsRepository implements ExamsRepository {
  @override
  Future<List<ExamModel>> getExamsByCategory(String categoryId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return ExamsMockData.exams
        .where((exam) => exam.categoryId == categoryId)
        .toList();
  }
}