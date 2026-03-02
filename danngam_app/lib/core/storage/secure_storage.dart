import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/storage_keys.dart';

class SecureStorage {
  final FlutterSecureStorage _storage;

  SecureStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: StorageKeys.kAccessToken, value: accessToken),
      _storage.write(key: StorageKeys.kRefreshToken, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() async =>
      _storage.read(key: StorageKeys.kAccessToken);

  Future<String?> getRefreshToken() async =>
      _storage.read(key: StorageKeys.kRefreshToken);

  Future<void> saveUserId(String userId) async =>
      _storage.write(key: StorageKeys.kUserId, value: userId);

  Future<String?> getUserId() async =>
      _storage.read(key: StorageKeys.kUserId);

  Future<void> saveUserRole(String role) async =>
      _storage.write(key: StorageKeys.kUserRole, value: role);

  Future<String?> getUserRole() async =>
      _storage.read(key: StorageKeys.kUserRole);

  Future<void> clearAll() async => _storage.deleteAll();
}
