import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Api {
  static const String _configuredUrl = String.fromEnvironment('API_URL');
  static const String _productionUrl = 'https://admin.stavialiving.com';
  static const int _localPort = 8000;

  static String get mainUrl {
    if (_configuredUrl.isNotEmpty) {
      return _configuredUrl;
    }
    if (kReleaseMode) {
      return _productionUrl;
    }
    return 'http://$_localHost:$_localPort';
  }

  static String get _localHost {
    if (!kIsWeb && Platform.isAndroid) {
      return '10.0.2.2';
    }
    return '127.0.0.1';
  }

  static String get apiUrl => '$mainUrl/api/v1';

  static String get adminUrl => '$apiUrl/admin';
}

class TokensManagement {
  static const String _authTokenKey = 'auth_token';

  static String authToken = '';

  static bool get isLoggedIn => authToken.isNotEmpty;

  static String get deviceName {
    if (kIsWeb) {
      return 'Stavia Admin Web';
    }
    return 'Stavia Admin ${Platform.operatingSystem}';
  }

  static Map<String, String> get headers => {
    'Accept': 'application/json',
    if (authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
  };

  static Future<void> loadTokens() async {
    final preferences = await SharedPreferences.getInstance();
    authToken = preferences.getString(_authTokenKey) ?? '';
  }

  static Future<void> setAuthToken(String token) async {
    authToken = token;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_authTokenKey, token);
  }

  static Future<void> clearTokens() async {
    authToken = '';
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_authTokenKey);
  }
}
