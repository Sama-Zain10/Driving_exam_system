import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage._();

  static final FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String _expiresKey = 'auth_expires_at';

  static Future<void> save(String token, DateTime expiresAt) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(
      key: _expiresKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
  }

  /// Returns the token, or null when it is missing or already expired.
  static Future<String?> read() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return null;

    final expires = await _storage.read(key: _expiresKey);
    final expiresAt = expires == null ? null : DateTime.tryParse(expires);

    if (expiresAt != null && !expiresAt.isAfter(DateTime.now())) {
      await clear();
      return null;
    }

    return token;
  }

  static Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _expiresKey);
  }
}