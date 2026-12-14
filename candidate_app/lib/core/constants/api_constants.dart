
class ApiConstants {
  ApiConstants._();

  // Local Firebase Emulator, reached from the Android Emulator through 10.0.2.2.
  // Replace it with the deployed URL when the backend team publishes it.
  static const String baseUrl =
      'http://10.0.2.2:5001/drivingtheoryapp-7f14d/us-central1';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
