import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/models/payment.dart';
import 'package:stavia_admin/payments/riverpod/payment_provider.dart';

final paymentProvider = StateNotifierProvider<PaymentProvider, PaymentState>((
  ref,
) {
  return PaymentProvider();
});

class PaymentState {
  const PaymentState({
    required this.successMessage,
    required this.errorMessage,
    required this.month,
    this.payments = const [],
    this.totals = const PaymentTotals(),
    this.methods = const [],
    this.status = '',
    this.currentPage = 1,
    this.hasMore = false,
  });

  final String successMessage;
  final String errorMessage;
  final DateTime month;
  final List<Payment> payments;
  final PaymentTotals totals;
  final List<String> methods;
  final String status;
  final int currentPage;
  final bool hasMore;
}

DateTime get _thisMonth => DateTime(DateTime.now().year, DateTime.now().month);

class PaymentInitial extends PaymentState {
  PaymentInitial()
    : super(successMessage: '', errorMessage: '', month: _thisMonth);
}

class PaymentStateLoading extends PaymentState {
  const PaymentStateLoading({
    required super.successMessage,
    required super.errorMessage,
    required super.month,
    super.payments,
    super.totals,
    super.methods,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class PaymentAvailable extends PaymentState {
  const PaymentAvailable({
    required super.successMessage,
    required super.errorMessage,
    required super.month,
    super.payments,
    super.totals,
    super.methods,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class PaymentNotAvailable extends PaymentState {
  const PaymentNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    required super.month,
    super.payments,
    super.totals,
    super.methods,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}
