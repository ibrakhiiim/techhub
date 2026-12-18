import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_session.dart';

class SecureStorageService {
  const SecureStorageService({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'auth_token';
  static const String _nameKey = 'user_name';

  Future<UserSession?> readSession() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final name = await _storage.read(key: _nameKey);
      if (token == null || name == null) return null;
      return UserSession(name: name, token: token);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession(UserSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _nameKey, value: session.name);
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _nameKey);
  }
}
