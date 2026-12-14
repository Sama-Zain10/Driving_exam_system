import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../models/exam_model.dart';
import 'exams_repository.dart';

class ApiExamsRepository implements ExamsRepository {
  ApiExamsRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  @override
  Future<List<ExamModel>> getExamsByCategory(String categoryId) async {
    try {
      final response = await _dio.get(
        '/getExams',
        queryParameters: {'categoryId': categoryId},
      );
      final items = response.data['exams'] as List<dynamic>;

      return items
          .map((item) => ExamModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}