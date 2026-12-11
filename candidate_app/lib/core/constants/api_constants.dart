
class ApiConstants {
  ApiConstants._();

  // Backend Base URL
  // We will replace this when the backend team sends the API.

  static const String baseUrl = 'https://YOUR_BACKEND_URL';

  // Request Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
}
