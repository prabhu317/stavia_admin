import 'dart:async';
import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/riverpod/auth_state.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/notifications/push_notifications.dart';
import 'package:stavia_admin/models/admin_user.dart';

class AuthProvider extends StateNotifier<AuthState> {
  AuthProvider() : super(const AuthInitial());

  void _setLoading() => state = AuthStateLoading(
    successMessage: state.successMessage,
    errorMessage: state.errorMessage,
    user: state.user,
  );

  void _fail(String message) => state = AuthNotAvailable(
    successMessage: '',
    errorMessage: message,
    user: state.user,
  );

  Future<bool> login({required String email, required String password}) async {
    try {
      _setLoading();
      final response = await DioServices.postJsonApi(
        url: '${Api.adminUrl}/auth/login',
        body: {
          'email': email.trim(),
          'password': password,
          'device_name': TokensManagement.deviceName,
        },
      );
      final responseBody = response.$2;
      final token = '${responseBody['token'] ?? ''}';
      final userJson = responseBody['user'];
      if (!DioServices.isSuccess(response.$1)) {
        _fail(DioServices.errorMessage(responseBody));
        return false;
      }
      if (token.isEmpty || userJson is! Map<String, dynamic>) {
        _fail('Something went wrong. Please try again later.');
        return false;
      }
      await TokensManagement.setAuthToken(token);
      state = AuthAvailable(
        successMessage: '',
        errorMessage: '',
        user: AdminUser.fromJson(userJson),
      );
      unawaited(PushNotifications.registerDevice());
      return true;
    } catch (e) {
      log('login error: $e');
      _fail('$e');
      return false;
    }
  }

  Future<bool> fetchMe() async {
    try {
      _setLoading();
      final response = await DioServices.getApi(url: '${Api.adminUrl}/me');
      final data = response.$2['data'];
      if (DioServices.isSuccess(response.$1) && data is Map<String, dynamic>) {
        state = AuthAvailable(
          successMessage: '',
          errorMessage: '',
          user: AdminUser.fromJson(data),
        );
        unawaited(PushNotifications.registerDevice());
        return true;
      }
      _fail(DioServices.errorMessage(response.$2));
      return false;
    } catch (e) {
      log('fetchMe error: $e');
      _fail('$e');
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading();
    if (TokensManagement.isLoggedIn) {
      await PushNotifications.unregisterDevice();
      await DioServices.postJsonApi(
        url: '${Api.apiUrl}/auth/logout',
        retries: 0,
      );
    }
    await clearSession();
  }

  Future<void> clearSession() async {
    await TokensManagement.clearTokens();
    await PushNotifications.forgetDevice();
    state = const AuthInitial();
  }
}
