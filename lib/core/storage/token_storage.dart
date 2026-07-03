import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';

class TokenStorage {
  TokenStorage._(this._preferences);

  static const _sessionKey = 'auth_session';
  static const _guestCartKey = 'guest_cart';
  static const _fcmDeviceTokenKey = 'fcm_device_token';

  final SharedPreferences _preferences;

  static Future<TokenStorage> create() async {
    final preferences = await SharedPreferences.getInstance();
    return TokenStorage._(preferences);
  }

  AuthSession? readSession() {
    final rawValue = _preferences.getString(_sessionKey);
    if (rawValue == null || rawValue.isEmpty) {
      return null;
    }
    final json = jsonDecode(rawValue);
    if (json is! Map<String, dynamic>) {
      return null;
    }
    return AuthSession.fromJson(json);
  }

  String? get accessToken => readSession()?.accessToken;

  String? get refreshToken => readSession()?.refreshToken;

  String? get fcmDeviceToken => _preferences.getString(_fcmDeviceTokenKey);

  Future<void> saveSession(AuthSession session) async {
    await _preferences.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  Future<void> saveFcmDeviceToken(String token) async {
    await _preferences.setString(_fcmDeviceTokenKey, token);
  }

  Future<void> clearFcmDeviceToken() async {
    await _preferences.remove(_fcmDeviceTokenKey);
  }

  String? readGuestCart() => _preferences.getString(_guestCartKey);

  Future<void> saveGuestCart(String value) async {
    await _preferences.setString(_guestCartKey, value);
  }

  Future<void> clearGuestCart() async {
    await _preferences.remove(_guestCartKey);
  }

  Future<void> clear() async {
    await _preferences.remove(_sessionKey);
  }
}
