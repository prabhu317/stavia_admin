import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/models/bed_options.dart';
import 'package:stavia_admin/models/resident.dart';
import 'package:stavia_admin/residents/riverpod/resident_state.dart';

typedef ResidentResult = ({bool isSuccess, String message, Resident? resident});

class ResidentProvider extends StateNotifier<ResidentState> {
  ResidentProvider() : super(const ResidentInitial());

  void _setLoading() => state = ResidentStateLoading(
    successMessage: '',
    errorMessage: '',
    residents: state.residents,
    counts: state.counts,
    search: state.search,
    status: state.status,
    currentPage: state.currentPage,
    hasMore: state.hasMore,
  );

  void _fail(String message) => state = ResidentNotAvailable(
    successMessage: '',
    errorMessage: message,
    residents: state.residents,
    counts: state.counts,
    search: state.search,
    status: state.status,
    currentPage: state.currentPage,
    hasMore: state.hasMore,
  );

  Future<bool> fetchResidents({String? search, String? status}) => _fetchPage(
    page: 1,
    search: search ?? state.search,
    status: status ?? state.status,
  );

  Future<bool> loadMore() => _fetchPage(
    page: state.currentPage + 1,
    search: state.search,
    status: state.status,
  );

  Future<bool> _fetchPage({
    required int page,
    required String search,
    required String status,
  }) async {
    try {
      _setLoading();
      final uri = Uri.parse('${Api.adminUrl}/residents').replace(
        queryParameters: {
          'page': '$page',
          if (search.isNotEmpty) 'search': search,
          if (status.isNotEmpty) 'status': status,
        },
      );
      final response = await DioServices.getApi(url: '$uri');
      final responseBody = response.$2;
      if (!DioServices.isSuccess(response.$1)) {
        _fail(DioServices.errorMessage(responseBody));
        return false;
      }
      final pageResidents = toMapList(responseBody['data'])
          .map(Resident.fromJson)
          .toList();
      final meta = PageMeta.fromJson(responseBody['meta']);
      state = ResidentAvailable(
        successMessage: '',
        errorMessage: '',
        residents: page == 1
            ? pageResidents
            : [...state.residents, ...pageResidents],
        counts: ResidentCounts.fromJson(responseBody['stats']),
        search: search,
        status: status,
        currentPage: meta.currentPage,
        hasMore: meta.hasMore,
      );
      return true;
    } catch (e) {
      log('fetchResidents error: $e');
      _fail('$e');
      return false;
    }
  }

  Future<ResidentResult> fetchResident(int residentId) => _residentRequest(
    () => DioServices.getApi(url: '${Api.adminUrl}/residents/$residentId'),
  );

  Future<ResidentResult> approve({
    required int residentId,
    required int bedId,
    required int tariffId,
    required String joiningDate,
    required String advanceAmount,
  }) => _residentRequest(
    () => DioServices.postJsonApi(
      url: '${Api.adminUrl}/residents/$residentId/approve',
      body: {
        'bed_id': bedId,
        'tariff_id': tariffId,
        'joining_date': joiningDate,
        if (advanceAmount.trim().isNotEmpty)
          'advance_amount': advanceAmount.trim(),
      },
    ),
    refreshList: true,
  );

  Future<ResidentResult> vacate({
    required int residentId,
    required String vacatingDate,
  }) => _residentRequest(
    () => DioServices.postJsonApi(
      url: '${Api.adminUrl}/residents/$residentId/vacate',
      body: {'vacating_date': vacatingDate},
    ),
    refreshList: true,
  );

  Future<ResidentResult> reactivate(int residentId) => _residentRequest(
    () => DioServices.postJsonApi(
      url: '${Api.adminUrl}/residents/$residentId/reactivate',
    ),
    refreshList: true,
  );

  Future<BedOptions?> fetchBedOptions({int? residentId}) async {
    try {
      final uri = Uri.parse('${Api.adminUrl}/bed-options').replace(
        queryParameters: {if (residentId != null) 'resident': '$residentId'},
      );
      final response = await DioServices.getApi(url: '$uri');
      return DioServices.isSuccess(response.$1)
          ? BedOptions.fromJson(response.$2)
          : null;
    } catch (e) {
      log('fetchBedOptions error: $e');
      return null;
    }
  }

  Future<ResidentResult> _residentRequest(
    Future<(int, Map<String, dynamic>)> Function() request, {
    bool refreshList = false,
  }) async {
    try {
      final response = await request();
      final data = response.$2['data'];
      if (DioServices.isSuccess(response.$1) && data is Map<String, dynamic>) {
        if (refreshList) {
          await fetchResidents();
        }
        return (
          isSuccess: true,
          message: '',
          resident: Resident.fromJson(data),
        );
      }
      return (
        isSuccess: false,
        message: DioServices.errorMessage(response.$2),
        resident: null,
      );
    } catch (e) {
      log('resident request error: $e');
      return (isSuccess: false, message: '$e', resident: null);
    }
  }
}
