import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/riverpod/auth_state.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/notifications/push_notifications.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/dashboard/riverpod/dashboard_state.dart';
import 'package:stavia_admin/issues/riverpod/issue_state.dart';
import 'package:stavia_admin/residents/riverpod/resident_state.dart';
import 'package:stavia_admin/shell/root_gate.dart';
import 'package:stavia_admin/shell/sign_out.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TokensManagement.loadTokens();
  await PushNotifications.initialize();

  final container = ProviderContainer();
  DioServices.onUnauthorized = () async {
    await container.read(authProvider.notifier).clearSession();
    resetAdminData(container);
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  };
  PushNotifications.onMessageReceived = () => _refreshAfterPush(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const StaviaAdminApp(),
    ),
  );
}

void _refreshAfterPush(ProviderContainer container) {
  if (!TokensManagement.isLoggedIn) {
    return;
  }
  container.read(dashboardProvider.notifier).fetchDashboard();
  if (container.read(residentProvider) is! ResidentInitial) {
    container.read(residentProvider.notifier).fetchResidents();
  }
  if (container.read(issueProvider) is! IssueInitial) {
    container.read(issueProvider.notifier).fetchIssues();
  }
}

class StaviaAdminApp extends StatelessWidget {
  const StaviaAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stavia Admin',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: AppTheme.light,
      home: const RootGate(),
    );
  }
}
