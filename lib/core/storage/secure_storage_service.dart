import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small JSON values in the phone's protected storage (Keychain / Keystore).
/// Storage that cannot be read or written must never stop the app, so a failure
/// reads as "nothing saved".
class SecureStorageService {
  const SecureStorageService([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  Future<Map<String, dynamic>?> read(String key) async {
    try {
      final raw = await _storage.read(key: key);
      final value = raw == null ? null : jsonDecode(raw);
      return value is Map<String, dynamic> ? value : null;
    } catch (e) {
      debugPrint('[STORAGE] read $key failed: ${e.runtimeType}');
      return null;
    }
  }

  /// False when it could not be saved.
  Future<bool> write(String key, Map<String, dynamic> value) async {
    try {
      await _storage.write(key: key, value: jsonEncode(value));
      return true;
    } catch (e) {
      debugPrint('[STORAGE] write $key failed: ${e.runtimeType}');
      return false;
    }
  }

  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      debugPrint('[STORAGE] delete $key failed: ${e.runtimeType}');
    }
  }
}
