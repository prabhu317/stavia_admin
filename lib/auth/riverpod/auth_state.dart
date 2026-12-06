import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/riverpod/auth_provider.dart';
import 'package:stavia_admin/models/admin_user.dart';

final authProvider = StateNotifierProvider<AuthProvider, AuthState>((ref) {
  return AuthProvider();
});

class AuthState {
  const AuthState({
    required this.successMessage,
    required this.errorMessage,
    this.user,
  });

  final String successMessage;
  final String errorMessage;
  final AdminUser? user;
}

class AuthInitial extends AuthState {
  const AuthInitial() : super(successMessage: '', errorMessage: '');
}

class AuthStateLoading extends AuthState {
  const AuthStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.user,
  });
}

class AuthAvailable extends AuthState {
  const AuthAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.user,
  });
}

class AuthNotAvailable extends AuthState {
  const AuthNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.user,
  });
}
