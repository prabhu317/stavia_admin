import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/electricity/riverpod/electricity_provider.dart';
import 'package:stavia_admin/models/electricity.dart';

final electricityProvider =
    StateNotifierProvider<ElectricityProvider, ElectricityState>((ref) {
      return ElectricityProvider();
    });

class ElectricityState {
  const ElectricityState({
    required this.successMessage,
    required this.errorMessage,
    this.bills = const [],
    this.stats = const ElectricityStats(),
    this.status = '',
    this.currentPage = 1,
    this.hasMore = false,
  });

  final String successMessage;
  final String errorMessage;
  final List<ElectricityBill> bills;
  final ElectricityStats stats;
  final String status;
  final int currentPage;
  final bool hasMore;
}

class ElectricityInitial extends ElectricityState {
  const ElectricityInitial() : super(successMessage: '', errorMessage: '');
}

class ElectricityStateLoading extends ElectricityState {
  const ElectricityStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.bills,
    super.stats,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class ElectricityAvailable extends ElectricityState {
  const ElectricityAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.bills,
    super.stats,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class ElectricityNotAvailable extends ElectricityState {
  const ElectricityNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.bills,
    super.stats,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}
