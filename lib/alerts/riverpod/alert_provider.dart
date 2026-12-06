import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/alerts/riverpod/alert_state.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/action_result.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/models/sent_alert.dart';

class AlertProvider extends StateNotifier<AlertState> {
  AlertProvider() : super(const AlertInitial());

  static const _maxRecipientPages = 20;

  Future<bool> fetchAlerts() => _fetchPage(1);

  Future<bool> loadMore() => _fetchPage(state.currentPage + 1);

  Future<bool> _fetchPage(int page) async {
    try {
      state = AlertStateLoading(
        successMessage: '',
        errorMessage: '',
        alerts: state.alerts,
        currentPage: state.currentPage,
        hasMore: state.hasMore,
      );
      final response = await DioServices.getApi(
        url: '${Api.adminUrl}/alerts?page=$page',
      );
      final responseBody = response.$2;
      if (!DioServices.isSuccess(response.$1)) {
        state = AlertNotAvailable(
          successMessage: '',
          errorMessage: DioServices.errorMessage(responseBody),
          alerts: state.alerts,
          currentPage: state.currentPage,
          hasMore: state.hasMore,
        );
        return false;
      }
      final pageAlerts = toMapList(responseBody['data'])
          .map(SentAlert.fromJson)
          .toList();
      final meta = PageMeta.fromJson(responseBody['meta']);
      state = AlertAvailable(
        successMessage: '',
        errorMessage: '',
        alerts: page == 1 ? pageAlerts : [...state.alerts, ...pageAlerts],
        currentPage: meta.currentPage,
        hasMore: meta.hasMore,
      );
      return true;
    } catch (e) {
      log('fetchAlerts error: $e');
      state = AlertNotAvailable(
        successMessage: '',
        errorMessage: '$e',
        alerts: state.alerts,
        currentPage: state.currentPage,
        hasMore: state.hasMore,
      );
      return false;
    }
  }

  Future<List<AlertRecipient>> fetchRecipients() async {
    final recipients = <AlertRecipient>[];
    try {
      for (var page = 1; page <= _maxRecipientPages; page++) {
        final response = await DioServices.getApi(
          url: '${Api.adminUrl}/residents?status=active&page=$page',
        );
        if (!DioServices.isSuccess(response.$1)) {
          break;
        }
        recipients.addAll(
          toMapList(response.$2['data']).map(
            (json) => AlertRecipient(
              id: toInt(json['id']),
              name: toText(json['name']),
            ),
          ),
        );
        if (!PageMeta.fromJson(response.$2['meta']).hasMore) {
          break;
        }
      }
    } catch (e) {
      log('fetchRecipients error: $e');
    }
    return recipients;
  }

  Future<ActionResult> sendAlert({
    required int? residentId,
    required String title,
    required String body,
  }) async {
    try {
      final response = await DioServices.postJsonApi(
        url: '${Api.adminUrl}/alerts',
        body: {
          'resident_id': residentId,
          'title': title.trim(),
          'body': body.trim(),
        },
      );
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
        );
      }
      await fetchAlerts();
      return (isSuccess: true, message: toText(response.$2['message']));
    } catch (e) {
      log('sendAlert error: $e');
      return (isSuccess: false, message: '$e');
    }
  }
}
