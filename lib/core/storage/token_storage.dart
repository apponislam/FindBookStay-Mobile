import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contract for persistent secure JWT token, device ID, and session storage.
abstract class TokenStorage {
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> clearTokens();
  Future<bool> hasAccessToken();

  Future<void> saveUserRaw(Map<String, dynamic> userMap);
  Future<Map<String, dynamic>?> getUserRaw();

  /// Persistent unique device identifier (`fbs_device_id`), preserved across logouts.
  Future<String> getOrCreateDeviceId();
  Future<String?> getDeviceId();
  Future<void> saveDeviceId(String deviceId);

  Future<void> clearAll();
}

/// SharedPreferences implementation of [TokenStorage].
class SharedPrefsTokenStorage implements TokenStorage {
  static const String _keyAccessToken = 'auth_access_token';
  static const String _keyRefreshToken = 'auth_refresh_token';
  static const String _keyUserJson = 'auth_user_json';
  static const String _keyDeviceId = 'fbs_device_id';

  final SharedPreferences? _prefs;

  SharedPrefsTokenStorage([this._prefs]);

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ?? await SharedPreferences.getInstance();
  }

  /// Generates a RFC4122 v4 UUID string without external dependencies.
  static String generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant 1

    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final b = bytes.map(hex).toList();
    return '${b[0]}${b[1]}${b[2]}${b[3]}-'
        '${b[4]}${b[5]}-'
        '${b[6]}${b[7]}-'
        '${b[8]}${b[9]}-'
        '${b[10]}${b[11]}${b[12]}${b[13]}${b[14]}${b[15]}';
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    final prefs = await _getPrefs();
    final existing = prefs.getString(_keyDeviceId);
    if (existing != null && existing.trim().isNotEmpty) {
      return existing.trim();
    }
    final generated = generateUuidV4();
    await prefs.setString(_keyDeviceId, generated);
    return generated;
  }

  @override
  Future<String?> getDeviceId() async {
    final prefs = await _getPrefs();
    final existing = prefs.getString(_keyDeviceId);
    if (existing == null || existing.trim().isEmpty) return null;
    return existing.trim();
  }

  @override
  Future<void> saveDeviceId(String deviceId) async {
    final trimmed = deviceId.trim();
    if (trimmed.isEmpty) return;
    final prefs = await _getPrefs();
    await prefs.setString(_keyDeviceId, trimmed);
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await _getPrefs();
    await prefs.setString(_keyAccessToken, accessToken);
    await prefs.setString(_keyRefreshToken, refreshToken);
  }

  @override
  Future<String?> getAccessToken() async {
    final prefs = await _getPrefs();
    return prefs.getString(_keyAccessToken);
  }

  @override
  Future<String?> getRefreshToken() async {
    final prefs = await _getPrefs();
    return prefs.getString(_keyRefreshToken);
  }

  @override
  Future<void> clearTokens() async {
    final prefs = await _getPrefs();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyRefreshToken);
  }

  @override
  Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> saveUserRaw(Map<String, dynamic> userMap) async {
    final prefs = await _getPrefs();
    await prefs.setString(_keyUserJson, jsonEncode(userMap));
  }

  @override
  Future<Map<String, dynamic>?> getUserRaw() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_keyUserJson);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearAll() async {
    final prefs = await _getPrefs();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyRefreshToken);
    await prefs.remove(_keyUserJson);
  }
}

/// Riverpod provider for [TokenStorage].
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return SharedPrefsTokenStorage();
});
