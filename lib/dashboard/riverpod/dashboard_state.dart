import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/dashboard/riverpod/dashboard_provider.dart';
import 'package:stavia_admin/models/dashboard_summary.dart';

final dashboardProvider =
    StateNotifierProvider<DashboardProvider, DashboardState>((ref) {
      return DashboardProvider();
    });

class DashboardState {
  const DashboardState({
    required this.successMessage,
    required this.errorMessage,
    this.summary,
  });

  final String successMessage;
  final String errorMessage;
  final DashboardSummary? summary;
}

class DashboardInitial extends DashboardState {
  const DashboardInitial() : super(successMessage: '', errorMessage: '');
}

class DashboardStateLoading extends DashboardState {
  const DashboardStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.summary,
  });
}

class DashboardAvailable extends DashboardState {
  const DashboardAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.summary,
  });
}

class DashboardNotAvailable extends DashboardState {
  const DashboardNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.summary,
  });
}
