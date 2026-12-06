import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/alerts/riverpod/alert_provider.dart';
import 'package:stavia_admin/models/sent_alert.dart';

final alertProvider = StateNotifierProvider<AlertProvider, AlertState>((ref) {
  return AlertProvider();
});

class AlertState {
  const AlertState({
    required this.successMessage,
    required this.errorMessage,
    this.alerts = const [],
    this.currentPage = 1,
    this.hasMore = false,
  });

  final String successMessage;
  final String errorMessage;
  final List<SentAlert> alerts;
  final int currentPage;
  final bool hasMore;
}

class AlertInitial extends AlertState {
  const AlertInitial() : super(successMessage: '', errorMessage: '');
}

class AlertStateLoading extends AlertState {
  const AlertStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.alerts,
    super.currentPage,
    super.hasMore,
  });
}

class AlertAvailable extends AlertState {
  const AlertAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.alerts,
    super.currentPage,
    super.hasMore,
  });
}

class AlertNotAvailable extends AlertState {
  const AlertNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.alerts,
    super.currentPage,
    super.hasMore,
  });
}
