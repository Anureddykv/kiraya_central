import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _authSessionKey = 'auth_session';

  final FlutterSecureStorage _storage;

  Future<String?> readAuthSession() {
    return _storage.read(key: _authSessionKey);
  }

  Future<void> writeAuthSession(String session) {
    return _storage.write(key: _authSessionKey, value: session);
  }

  Future<void> clearAuthSession() {
    return _storage.delete(key: _authSessionKey);
  }
}
