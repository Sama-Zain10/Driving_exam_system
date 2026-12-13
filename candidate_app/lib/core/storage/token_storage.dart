import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage._();

  static final FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';

  static Future<void> save(String token) {
    return _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> read() {
    return _storage.read(key: _tokenKey);
  }

  static Future<void> clear() {
    return _storage.delete(key: _tokenKey);
  }
}