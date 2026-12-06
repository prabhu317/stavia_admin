import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/models/resident.dart';
import 'package:stavia_admin/residents/riverpod/resident_provider.dart';

final residentProvider = StateNotifierProvider<ResidentProvider, ResidentState>(
  (ref) {
    return ResidentProvider();
  },
);

class ResidentState {
  const ResidentState({
    required this.successMessage,
    required this.errorMessage,
    this.residents = const [],
    this.counts = const ResidentCounts(),
    this.search = '',
    this.status = '',
    this.currentPage = 1,
    this.hasMore = false,
  });

  final String successMessage;
  final String errorMessage;
  final List<Resident> residents;
  final ResidentCounts counts;
  final String search;
  final String status;
  final int currentPage;
  final bool hasMore;
}

class ResidentInitial extends ResidentState {
  const ResidentInitial() : super(successMessage: '', errorMessage: '');
}

class ResidentStateLoading extends ResidentState {
  const ResidentStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.residents,
    super.counts,
    super.search,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class ResidentAvailable extends ResidentState {
  const ResidentAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.residents,
    super.counts,
    super.search,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class ResidentNotAvailable extends ResidentState {
  const ResidentNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.residents,
    super.counts,
    super.search,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}
