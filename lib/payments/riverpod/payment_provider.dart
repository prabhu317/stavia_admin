import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/models/payment.dart';
import 'package:stavia_admin/payments/riverpod/payment_state.dart';

typedef PaymentResult = ({bool isSuccess, String message});

class PaymentProvider extends StateNotifier<PaymentState> {
  PaymentProvider() : super(PaymentInitial());

  static final _monthFormat = DateFormat('yyyy-MM');

  String get _monthParameter => _monthFormat.format(state.month);

  void _setLoading(DateTime month, String status) =>
      state = PaymentStateLoading(
        successMessage: '',
        errorMessage: '',
        month: month,
        payments: state.payments,
        totals: state.totals,
        methods: state.methods,
        status: status,
        currentPage: state.currentPage,
        hasMore: state.hasMore,
      );

  void _fail(String message) => state = PaymentNotAvailable(
    successMessage: '',
    errorMessage: message,
    month: state.month,
    payments: state.payments,
    totals: state.totals,
    methods: state.methods,
    status: state.status,
    currentPage: state.currentPage,
    hasMore: state.hasMore,
  );

  Future<bool> fetchPayments({DateTime? month, String? status}) => _fetchPage(
    page: 1,
    month: month ?? state.month,
    status: status ?? state.status,
  );

  Future<bool> loadMore() => _fetchPage(
    page: state.currentPage + 1,
    month: state.month,
    status: state.status,
  );

  Future<bool> _fetchPage({
    required int page,
    required DateTime month,
    required String status,
  }) async {
    try {
      _setLoading(month, status);
      final uri = Uri.parse('${Api.adminUrl}/payments').replace(
        queryParameters: {
          'page': '$page',
          'month': _monthFormat.format(month),
          if (status.isNotEmpty) 'status': status,
        },
      );
      final response = await DioServices.getApi(url: '$uri');
      final responseBody = response.$2;
      if (!DioServices.isSuccess(response.$1)) {
        _fail(DioServices.errorMessage(responseBody));
        return false;
      }
      final pagePayments = toMapList(responseBody['data'])
          .map(Payment.fromJson)
          .toList();
      final meta = PageMeta.fromJson(responseBody['meta']);
      final methods = responseBody['methods'];
      state = PaymentAvailable(
        successMessage: '',
        errorMessage: '',
        month: month,
        payments: page == 1
            ? pagePayments
            : [...state.payments, ...pagePayments],
        totals: PaymentTotals.fromJson(responseBody['stats']),
        methods: methods is List ? methods.map(toText).toList() : const [],
        status: status,
        currentPage: meta.currentPage,
        hasMore: meta.hasMore,
      );
      return true;
    } catch (e) {
      log('fetchPayments error: $e');
      _fail('$e');
      return false;
    }
  }

  Future<PaymentResult> generateMonthlyRent() => _action(
    () => DioServices.postJsonApi(
      url: '${Api.adminUrl}/payments/generate',
      body: {'month': _monthParameter},
    ),
  );

  Future<PaymentResult> recordPayment({
    required int paymentId,
    required String amount,
    required String method,
  }) => _action(
    () => DioServices.postJsonApi(
      url: '${Api.adminUrl}/payments/$paymentId/record',
      body: {'amount': amount.trim(), 'method': method},
    ),
    successMessage: 'Payment recorded.',
  );

  Future<PaymentResult> markUnpaid(int paymentId) => _action(
    () => DioServices.postJsonApi(
      url: '${Api.adminUrl}/payments/$paymentId/mark-unpaid',
    ),
    successMessage: 'Payment marked as unpaid.',
  );

  Future<PaymentResult> deleteBill(int paymentId) => _action(
    () => DioServices.deleteJsonApi(url: '${Api.adminUrl}/payments/$paymentId'),
    successMessage: 'Bill deleted.',
  );

  Future<PaymentResult> _action(
    Future<(int, Map<String, dynamic>)> Function() request, {
    String? successMessage,
  }) async {
    try {
      final response = await request();
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
        );
      }
      await fetchPayments();
      return (
        isSuccess: true,
        message: successMessage ?? toText(response.$2['message']),
      );
    } catch (e) {
      log('payment action error: $e');
      return (isSuccess: false, message: '$e');
    }
  }
}
