import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// True when the server says the exam time is over.
  bool get isExpired =>
      statusCode != 401 && message.toLowerCase().contains('expired');

  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    final data = response?.data;
    final status = response?.statusCode;

    if (data is Map && data['message'] is String) {
      final message = data['message'] as String;

      if (status == 401 && message.toLowerCase().contains('token')) {
        return ApiException(
          'Your session has expired. Please log out and log in again.',
          statusCode: status,
        );
      }

      return ApiException(message, statusCode: status);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(
          'Cannot reach the server. Check your connection and try again.',
        );
      default:
        return ApiException(
          'Something went wrong. Please try again.',
          statusCode: status,
        );
    }
  }

  @override
  String toString() => message;
}