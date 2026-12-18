import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_session.dart';

class SecureStorageService {
  const SecureStorageService({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'auth_token';
  static const String _nameKey = 'user_name';
  static const Duration _timeout = Duration(seconds: 3);

  Future<UserSession?> readSession() async {
    try {
      final token = await _storage.read(key: _tokenKey).timeout(_timeout);
      final name = await _storage.read(key: _nameKey).timeout(_timeout);
      if (token == null || name == null) return null;
      return UserSession(name: name, token: token);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession(UserSession session) async {
    await _storage.write(key: _tokenKey, value: session.token).timeout(_timeout);
    await _storage.write(key: _nameKey, value: session.name).timeout(_timeout);
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey).timeout(_timeout);
    await _storage.delete(key: _nameKey).timeout(_timeout);
  }
}
