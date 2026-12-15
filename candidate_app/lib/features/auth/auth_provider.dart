import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import 'auth_api.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthApi? api}) : _api = api ?? AuthApi();

  final AuthApi _api;

  bool _isRestoring = true;
  bool _isLoading = false;
  String? _error;
  bool _isLoggedIn = false;

  bool get isRestoring => _isRestoring;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _isLoggedIn;

  
Future<void> restoreSession() async {
  if (!_isRestoring) return;

  try {
    debugPrint('AUTH: Restoring session...');

    final token = await TokenStorage.read();

    _isLoggedIn = token != null;

    debugPrint('AUTH: Token exists = ${token != null}');
  } catch (e) {
    debugPrint('AUTH RESTORE ERROR: $e');
    _isLoggedIn = false;
  } finally {
    _isRestoring = false;
    notifyListeners();
    debugPrint('AUTH: Restore completed');
  }
}


  Future<void> login(String email, String password) {
    return _run(() => _signIn(email, password));
  }
Future<void> register(String name, String email, String password) {
  return _run(() async {
    await _api.register(
      name: name,
      email: email,
      password: password,
    );
  });
}

  Future<void> _signIn(String email, String password) async {
    final tokens = await _api.login(email: email, password: password);
    await TokenStorage.save(tokens.idToken, tokens.expiresAt);
    _isLoggedIn = true;
  }

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await action();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await TokenStorage.clear();
    _isLoggedIn = false;
    notifyListeners();
  }
}