import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../models/category_model.dart';
import 'categories_repository.dart';

class ApiCategoriesRepository implements CategoriesRepository {
  ApiCategoriesRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get('/getCategories');
      final items = response.data['categories'] as List<dynamic>;

      return items
          .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}