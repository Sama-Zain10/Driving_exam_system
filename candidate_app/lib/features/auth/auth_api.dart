import 'package:dio/dio.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';

class AuthTokens {
  const AuthTokens({required this.idToken, required this.expiresAt});

  final String idToken;
  final DateTime expiresAt;
}

class AuthApi {
  AuthApi({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _dio.post(
        '/registerCandidate',
        data: {'name': name, 'email': email, 'password': password},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/loginCandidate',
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      final expiresIn = (data['expiresIn'] as num).toInt();

      return AuthTokens(
        idToken: data['idToken'] as String,
        expiresAt: DateTime.now().add(Duration(seconds: expiresIn - 60)),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}