import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/dashboard/riverpod/dashboard_state.dart';
import 'package:stavia_admin/models/dashboard_summary.dart';

class DashboardProvider extends StateNotifier<DashboardState> {
  DashboardProvider() : super(const DashboardInitial());

  Future<bool> fetchDashboard() async {
    try {
      state = DashboardStateLoading(
        successMessage: '',
        errorMessage: '',
        summary: state.summary,
      );
      final response = await DioServices.getApi(
        url: '${Api.adminUrl}/dashboard',
      );
      if (DioServices.isSuccess(response.$1)) {
        state = DashboardAvailable(
          successMessage: '',
          errorMessage: '',
          summary: DashboardSummary.fromJson(response.$2),
        );
        return true;
      }
      state = DashboardNotAvailable(
        successMessage: '',
        errorMessage: DioServices.errorMessage(response.$2),
        summary: state.summary,
      );
      return false;
    } catch (e) {
      log('fetchDashboard error: $e');
      state = DashboardNotAvailable(
        successMessage: '',
        errorMessage: '$e',
        summary: state.summary,
      );
      return false;
    }
  }
}
