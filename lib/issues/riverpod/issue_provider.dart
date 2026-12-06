import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/issues/riverpod/issue_state.dart';
import 'package:stavia_admin/models/issue.dart';

typedef IssueResult = ({bool isSuccess, String message, Issue? issue});

class IssueProvider extends StateNotifier<IssueState> {
  IssueProvider() : super(const IssueInitial());

  void _fail(String message) => state = IssueNotAvailable(
    successMessage: '',
    errorMessage: message,
    issues: state.issues,
    counts: state.counts,
    status: state.status,
    currentPage: state.currentPage,
    hasMore: state.hasMore,
  );

  Future<bool> fetchIssues({String? status}) =>
      _fetchPage(page: 1, status: status ?? state.status);

  Future<bool> loadMore() =>
      _fetchPage(page: state.currentPage + 1, status: state.status);

  Future<bool> _fetchPage({required int page, required String status}) async {
    try {
      state = IssueStateLoading(
        successMessage: '',
        errorMessage: '',
        issues: state.issues,
        counts: state.counts,
        status: status,
        currentPage: state.currentPage,
        hasMore: state.hasMore,
      );
      final uri = Uri.parse('${Api.adminUrl}/issues').replace(
        queryParameters: {
          'page': '$page',
          if (status.isNotEmpty) 'status': status,
        },
      );
      final response = await DioServices.getApi(url: '$uri');
      final responseBody = response.$2;
      if (!DioServices.isSuccess(response.$1)) {
        _fail(DioServices.errorMessage(responseBody));
        return false;
      }
      final pageIssues = toMapList(responseBody['data'])
          .map(Issue.fromJson)
          .toList();
      final meta = PageMeta.fromJson(responseBody['meta']);
      state = IssueAvailable(
        successMessage: '',
        errorMessage: '',
        issues: page == 1 ? pageIssues : [...state.issues, ...pageIssues],
        counts: IssueCounts.fromJson(responseBody['stats']),
        status: status,
        currentPage: meta.currentPage,
        hasMore: meta.hasMore,
      );
      return true;
    } catch (e) {
      log('fetchIssues error: $e');
      _fail('$e');
      return false;
    }
  }

  Future<IssueResult> fetchIssue(int issueId) async {
    try {
      final response = await DioServices.getApi(
        url: '${Api.adminUrl}/issues/$issueId',
      );
      final data = response.$2['data'];
      if (!DioServices.isSuccess(response.$1) ||
          data is! Map<String, dynamic>) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
          issue: null,
        );
      }
      return (isSuccess: true, message: '', issue: Issue.fromJson(data));
    } catch (e) {
      log('fetchIssue error: $e');
      return (isSuccess: false, message: '$e', issue: null);
    }
  }

  Future<(bool, String)> updateIssue({
    required int issueId,
    required String status,
    required String priority,
    required String response,
  }) async {
    try {
      final result = await DioServices.putJsonApi(
        url: '${Api.adminUrl}/issues/$issueId',
        body: {
          'status': status,
          'priority': priority,
          'response': response.trim(),
        },
      );
      if (!DioServices.isSuccess(result.$1)) {
        return (false, DioServices.errorMessage(result.$2));
      }
      await fetchIssues();
      return (true, 'Issue updated.');
    } catch (e) {
      log('updateIssue error: $e');
      return (false, '$e');
    }
  }
}
