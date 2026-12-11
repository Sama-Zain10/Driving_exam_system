import '../models/exam_model.dart';

class ExamsMockData {
  ExamsMockData._();

  static final List<ExamModel> exams = [
    ExamModel(
      id: 'exam-1',
      categoryId: 'cat-1',
      title: 'Traffic Signs Basics',
      examDate: DateTime(2026, 12, 15),
      durationMinutes: 20,
      questionCount: 15,
      showFinalScore: true,
    ),
    ExamModel(
      id: 'exam-2',
      categoryId: 'cat-1',
      title: 'Road Safety Rules',
      examDate: DateTime(2026, 12, 18),
      durationMinutes: 30,
      questionCount: 25,
      showFinalScore: false,
      activeCandidates: 2,
    ),
    ExamModel(
      id: 'exam-3',
      categoryId: 'cat-1',
      title: 'Right of Way',
      examDate: DateTime(2026, 12, 15),
      durationMinutes: 15,
      questionCount: 10,
      showFinalScore: true,
      alreadyTaken: true,
    ),
    ExamModel(
      id: 'exam-4',
      categoryId: 'cat-2',
      title: 'Motorbike Safety Gear',
      examDate: DateTime(2026, 12, 20),
      durationMinutes: 15,
      questionCount: 12,
      showFinalScore: true,
      activeCandidates: 1,
    ),
  ];
}