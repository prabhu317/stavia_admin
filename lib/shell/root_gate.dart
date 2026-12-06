import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/riverpod/auth_state.dart';
import 'package:stavia_admin/auth/screens/login_screen.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/widgets/app_logo.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/shell/main_shell.dart';
import 'package:stavia_admin/shell/sign_out.dart';

class RootGate extends ConsumerStatefulWidget {
  const RootGate({super.key});

  @override
  ConsumerState<RootGate> createState() => _RootGateState();
}

class _RootGateState extends ConsumerState<RootGate> {
  @override
  void initState() {
    super.initState();
    if (TokensManagement.isLoggedIn) {
      Future.microtask(() => ref.read(authProvider.notifier).fetchMe());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (!TokensManagement.isLoggedIn) {
      return const LoginScreen();
    }
    if (authState.user == null) {
      return _SplashScreen(
        errorMessage: authState is AuthNotAvailable
            ? authState.errorMessage
            : null,
        onRetry: () => ref.read(authProvider.notifier).fetchMe(),
        onSignOut: () => signOut(ref),
      );
    }
    return const MainShell();
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({
    required this.errorMessage,
    required this.onRetry,
    required this.onSignOut,
  });

  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(),
                if (errorMessage == null)
                  const LoadingView()
                else ...[
                  ErrorView(message: errorMessage!, onRetry: onRetry),
                  TextButton(
                    onPressed: onSignOut,
                    child: const Text(
                      'Log out',
                      style: TextStyle(color: AppColors.zinc600),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
