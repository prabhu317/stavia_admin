import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/action_result.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/electricity/riverpod/electricity_state.dart';
import 'package:stavia_admin/models/electricity.dart';
import 'package:stavia_admin/models/room.dart';

typedef BillResult = ({bool isSuccess, String message, ElectricityBill? bill});
typedef SharesResult = ({
  bool isSuccess,
  String message,
  List<ElectricityShare> shares,
});

class ElectricityProvider extends StateNotifier<ElectricityState> {
  ElectricityProvider() : super(const ElectricityInitial());

  static final _apiMonth = DateFormat('yyyy-MM');

  void _fail(String message, String status) => state = ElectricityNotAvailable(
    successMessage: '',
    errorMessage: message,
    bills: state.bills,
    stats: state.stats,
    status: status,
    currentPage: state.currentPage,
    hasMore: state.hasMore,
  );

  Future<bool> fetchBills({String? status}) =>
      _fetchPage(page: 1, status: status ?? state.status);

  Future<bool> loadMore() =>
      _fetchPage(page: state.currentPage + 1, status: state.status);

  Future<bool> _fetchPage({required int page, required String status}) async {
    try {
      state = ElectricityStateLoading(
        successMessage: '',
        errorMessage: '',
        bills: state.bills,
        stats: state.stats,
        status: status,
        currentPage: state.currentPage,
        hasMore: state.hasMore,
      );
      final uri = Uri.parse('${Api.adminUrl}/electricity-bills').replace(
        queryParameters: {
          'page': '$page',
          if (status.isNotEmpty) 'status': status,
        },
      );
      final response = await DioServices.getApi(url: '$uri');
      final responseBody = response.$2;
      if (!DioServices.isSuccess(response.$1)) {
        _fail(DioServices.errorMessage(responseBody), status);
        return false;
      }
      final pageBills = toMapList(responseBody['data'])
          .map(ElectricityBill.fromJson)
          .toList();
      final meta = PageMeta.fromJson(responseBody['meta']);
      state = ElectricityAvailable(
        successMessage: '',
        errorMessage: '',
        bills: page == 1 ? pageBills : [...state.bills, ...pageBills],
        stats: ElectricityStats.fromJson(responseBody['stats']),
        status: status,
        currentPage: meta.currentPage,
        hasMore: meta.hasMore,
      );
      return true;
    } catch (e) {
      log('fetchBills error: $e');
      _fail('$e', status);
      return false;
    }
  }

  Future<BillResult> fetchBill(int billId) => _billRequest(
    DioServices.getApi(url: '${Api.adminUrl}/electricity-bills/$billId'),
    '',
    refreshList: false,
  );

  Future<BillResult> saveBill({
    required int? billId,
    required int roomId,
    required DateTime month,
    required String amount,
  }) {
    final body = {
      'room_id': roomId,
      'billing_month': _apiMonth.format(month),
      'amount': amount.trim(),
    };
    return _billRequest(
      billId == null
          ? DioServices.postJsonApi(
              url: '${Api.adminUrl}/electricity-bills',
              body: body,
            )
          : DioServices.putJsonApi(
              url: '${Api.adminUrl}/electricity-bills/$billId',
              body: body,
            ),
      billId == null ? 'Bill saved as a draft.' : 'Bill updated.',
    );
  }

  Future<BillResult> finalize(int billId) => _billRequest(
    DioServices.postJsonApi(
      url: '${Api.adminUrl}/electricity-bills/$billId/finalize',
    ),
    'Bill split between the residents and added to their rent bills.',
  );

  Future<ActionResult> deleteBill(int billId) async {
    try {
      final response = await DioServices.deleteJsonApi(
        url: '${Api.adminUrl}/electricity-bills/$billId',
      );
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
        );
      }
      await fetchBills();
      return (isSuccess: true, message: 'Bill deleted.');
    } catch (e) {
      log('deleteBill error: $e');
      return (isSuccess: false, message: '$e');
    }
  }

  Future<BillResult> _billRequest(
    Future<(int, Map<String, dynamic>)> request,
    String successMessage, {
    bool refreshList = true,
  }) async {
    try {
      final response = await request;
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
          bill: null,
        );
      }
      if (refreshList) {
        await fetchBills();
      }
      return (
        isSuccess: true,
        message: successMessage,
        bill: ElectricityBill.fromJson(
          response.$2['data'] as Map<String, dynamic>,
        ),
      );
    } catch (e) {
      log('electricity bill error: $e');
      return (isSuccess: false, message: '$e', bill: null);
    }
  }

  Future<SharesResult> fetchUnpaidShares() async {
    try {
      final response = await DioServices.getApi(
        url: '${Api.adminUrl}/electricity-shares/unpaid',
      );
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
          shares: <ElectricityShare>[],
        );
      }
      return (
        isSuccess: true,
        message: '',
        shares: toMapList(response.$2['data'])
            .map(ElectricityShare.fromJson)
            .toList(),
      );
    } catch (e) {
      log('fetchUnpaidShares error: $e');
      return (isSuccess: false, message: '$e', shares: <ElectricityShare>[]);
    }
  }

  Future<ActionResult> markSharePaid(int shareId) async {
    try {
      final response = await DioServices.postJsonApi(
        url: '${Api.adminUrl}/electricity-shares/$shareId/mark-paid',
      );
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
        );
      }
      await fetchBills();
      return (isSuccess: true, message: 'Share marked as paid.');
    } catch (e) {
      log('markSharePaid error: $e');
      return (isSuccess: false, message: '$e');
    }
  }

  Future<List<Room>> fetchRoomChoices() async {
    try {
      final response = await DioServices.getApi(url: '${Api.adminUrl}/rooms');
      if (!DioServices.isSuccess(response.$1)) {
        return [];
      }
      return toMapList(response.$2['data']).map(Room.fromJson).toList();
    } catch (e) {
      log('fetchRoomChoices error: $e');
      return [];
    }
  }
}
