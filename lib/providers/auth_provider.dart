import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/user_session.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../utils/error_messages.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._api, this._secureStorage);

  final ApiService _api;
  final SecureStorageService _secureStorage;

  UserSession? _session;
  AppUser? _user;
  bool _isLoading = false;
  bool _isRestoring = true;
  String? _error;

  UserSession? get session => _session;
  AppUser? get user => _user;
  bool get isLoggedIn => _session != null;
  bool get isLoading => _isLoading;
  bool get isRestoring => _isRestoring;
  String? get error => _error;

  Future<void> restoreSession() async {
    _session = await _secureStorage.readSession();
    _isRestoring = false;
    notifyListeners();
    await validateSession();
  }

  Future<void> validateSession() async {
    final session = _session;
    if (session == null) return;

    try {
      _user = await _api.fetchCurrentUser(session.token);
      _error = null;
    } on UnauthorizedException catch (e) {
      await _clearSession();
      _error = e.message;
    } catch (e) {
      debugPrint('TechHub: профиль не обновлён (офлайн?) — $e');
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.login(
        username: username.trim(),
        password: password,
      );
      final session = UserSession(name: result.user.fullName, token: result.token);
      await _secureStorage.saveSession(session);
      _session = session;
      _user = result.user;
      return true;
    } catch (e) {
      _error = describeError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _clearSession();
    _error = null;
    notifyListeners();
  }

  Future<void> _clearSession() async {
    try {
      await _secureStorage.clear();
    } catch (e) {
      debugPrint('TechHub: не удалось очистить токен — $e');
    }
    _session = null;
    _user = null;
  }
}
