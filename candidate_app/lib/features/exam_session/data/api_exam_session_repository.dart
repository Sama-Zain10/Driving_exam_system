import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../exams/models/exam_model.dart';
import '../models/exam_finish_response.dart';
import '../models/exam_session_data.dart';
import '../models/question_model.dart';
import 'exam_session_repository.dart';

class ApiExamSessionRepository implements ExamSessionRepository {
  ApiExamSessionRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  @override
  Future<ExamSessionData> startExam(ExamModel exam) async {
    try {
      // Load the questions first, so a failure here never leaves an active
      // session (and a used capacity slot) behind on the server.
      final questionsResponse = await _dio.get(
        '/getQuestions',
        queryParameters: {'examId': exam.id},
      );
      final questions = (questionsResponse.data['questions'] as List<dynamic>)
          .map((item) => QuestionModel.fromJson(item as Map<String, dynamic>))
          .toList();

      final response = await _dio.post(
        '/startExam',
        data: {'examId': exam.id},
      );
      final data = response.data as Map<String, dynamic>;

      return ExamSessionData(
        sessionId: data['sessionId'] as String,
        deadline: DateTime.parse(data['deadline'] as String),
        questions: questions,
        clockOffset: _clockOffset(response),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> submitAnswer({
    required String sessionId,
    required String questionId,
    required bool answer,
    required int currentQuestion,
  }) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        await _dio.post(
          '/submitAnswer',
          data: {
            'sessionId': sessionId,
            'questionId': questionId,
            'answer': answer,
            'currentQuestion': currentQuestion,
          },
        );
        return;
      } on DioException catch (e) {
        final error = ApiException.fromDio(e);
        // 409 means the session changed while saving, so try again.
        if (error.statusCode == 409 && attempt < 2) continue;
        throw error;
      }
    }
  }

  @override
  Future<ExamFinishResponse> finishExam(String sessionId) async {
    try {
      final response = await _dio.post(
        '/finishExam',
        data: {'sessionId': sessionId},
      );
      final data = response.data as Map<String, dynamic>;

      return ExamFinishResponse(
        score: data['score'] as int?,
        total: data['totalQuestions'] as int?,
        timeTakenSeconds: data['timeTakenSeconds'] as int?,
      );
    } on DioException catch (e) {
      final error = ApiException.fromDio(e);
      if (error.isExpired) return _loadExpiredResult(sessionId);
      throw error;
    }
  }

  @override
  Future<ExamFinishResponse> leaveExam(String sessionId) async {
    try {
      final response = await _dio.post(
        '/leaveExam',
        data: {'sessionId': sessionId},
      );
      final data = response.data as Map<String, dynamic>;

      return ExamFinishResponse(
        score: data['score'] as int?,
        timeTakenSeconds: data['timeTakenSeconds'] as int?,
      );
    } on DioException catch (e) {
      final error = ApiException.fromDio(e);
      if (error.isExpired) return _loadExpiredResult(sessionId);
      throw error;
    }
  }

  /// When the time is over, the server closes the session itself and we read
  /// the final result from it.
  Future<ExamFinishResponse> _loadExpiredResult(String sessionId) async {
    try {
      final response = await _dio.get(
        '/getMyExamResult',
        queryParameters: {'sessionId': sessionId},
      );
      final result = response.data['result'] as Map<String, dynamic>;

      return ExamFinishResponse(
        score: result['score'] as int?,
        total: result['totalQuestions'] as int?,
        timeTakenSeconds: result['timeTakenSeconds'] as int?,
        expired: true,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Duration _clockOffset(Response<dynamic> response) {
    final header = response.headers.value('date');
    if (header == null) return Duration.zero;

    try {
      final offset = HttpDate.parse(header).difference(DateTime.now().toUtc());
      return offset.abs() < const Duration(seconds: 3) ? Duration.zero : offset;
    } catch (_) {
      return Duration.zero;
    }
  }
}