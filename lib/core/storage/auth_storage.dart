import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_storage/get_storage.dart';

abstract class AuthStorage {
  Future<void> saveAccessToken(String token);
  Future<String?> getAccessToken();
  Future<void> saveRefreshToken(String token);
  Future<String?> getRefreshToken();
  Future<void> saveUserProfile(Map<String, dynamic> userJson);
  Map<String, dynamic>? getUserProfile();
  Future<void> clearAuthData();
  Future<bool> hasLocalSession();
}

class AuthStorageImpl implements AuthStorage {
  AuthStorageImpl({
    FlutterSecureStorage? secureStorage,
    GetStorage? getStorage,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _getStorage = getStorage ?? GetStorage();

  final FlutterSecureStorage _secureStorage;
  final GetStorage _getStorage;

  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserProfile = 'user_profile_cache';

  @override
  Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(key: _keyAccessToken, value: token);
  }

  @override
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _keyAccessToken);
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: _keyRefreshToken, value: token);
  }

  @override
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _keyRefreshToken);
  }

  @override
  Future<void> saveUserProfile(Map<String, dynamic> userJson) async {
    await _getStorage.write(_keyUserProfile, jsonEncode(userJson));
  }

  @override
  Map<String, dynamic>? getUserProfile() {
    final raw = _getStorage.read<String>(_keyUserProfile);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> clearAuthData() async {
    await _secureStorage.delete(key: _keyAccessToken);
    await _secureStorage.delete(key: _keyRefreshToken);
    await _getStorage.remove(_keyUserProfile);
  }

  @override
  Future<bool> hasLocalSession() async {
    final refreshToken = await getRefreshToken();
    return refreshToken != null && refreshToken.trim().isNotEmpty;
  }
}
