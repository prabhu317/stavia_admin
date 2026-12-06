import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/alerts/riverpod/alert_state.dart';
import 'package:stavia_admin/auth/riverpod/auth_state.dart';
import 'package:stavia_admin/dashboard/riverpod/dashboard_state.dart';
import 'package:stavia_admin/electricity/riverpod/electricity_state.dart';
import 'package:stavia_admin/expenses/riverpod/expense_state.dart';
import 'package:stavia_admin/issues/riverpod/issue_state.dart';
import 'package:stavia_admin/payments/riverpod/payment_state.dart';
import 'package:stavia_admin/residents/riverpod/resident_state.dart';
import 'package:stavia_admin/rooms/riverpod/room_state.dart';

void resetAdminData(ProviderContainer container) {
  container
    ..invalidate(dashboardProvider)
    ..invalidate(residentProvider)
    ..invalidate(paymentProvider)
    ..invalidate(issueProvider)
    ..invalidate(roomProvider)
    ..invalidate(electricityProvider)
    ..invalidate(expenseProvider)
    ..invalidate(alertProvider);
}

Future<void> signOut(WidgetRef ref) async {
  await ref.read(authProvider.notifier).logout();
  ref
    ..invalidate(dashboardProvider)
    ..invalidate(residentProvider)
    ..invalidate(paymentProvider)
    ..invalidate(issueProvider)
    ..invalidate(roomProvider)
    ..invalidate(electricityProvider)
    ..invalidate(expenseProvider)
    ..invalidate(alertProvider);
}
