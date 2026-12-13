import 'package:flutter/foundation.dart';

import '../../core/storage/token_storage.dart';

class AuthProvider extends ChangeNotifier {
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

    final token = await TokenStorage.read();
    _isLoggedIn = token != null && token.isNotEmpty;
    _isRestoring = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // TODO: call the login API and save the real token
      await Future.delayed(const Duration(seconds: 1));
      await TokenStorage.save('mock-token');
      _isLoggedIn = true;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));
      await TokenStorage.save('mock-token');
      _isLoggedIn = true;
    } catch (e) {
      _error = e.toString();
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