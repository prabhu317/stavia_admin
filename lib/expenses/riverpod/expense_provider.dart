import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/action_result.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/expenses/riverpod/expense_state.dart';
import 'package:stavia_admin/models/expense.dart';

class ExpenseProvider extends StateNotifier<ExpenseState> {
  ExpenseProvider() : super(const ExpenseInitial());

  void _fail(String message, String category, String period) =>
      state = ExpenseNotAvailable(
        successMessage: '',
        errorMessage: message,
        expenses: state.expenses,
        report: state.report,
        category: category,
        period: period,
        currentPage: state.currentPage,
        hasMore: state.hasMore,
      );

  Future<bool> fetchExpenses({String? category, String? period}) => _fetchPage(
    page: 1,
    category: category ?? state.category,
    period: period ?? state.period,
  );

  Future<bool> loadMore() => _fetchPage(
    page: state.currentPage + 1,
    category: state.category,
    period: state.period,
  );

  Future<bool> _fetchPage({
    required int page,
    required String category,
    required String period,
  }) async {
    try {
      state = ExpenseStateLoading(
        successMessage: '',
        errorMessage: '',
        expenses: state.expenses,
        report: state.report,
        category: category,
        period: period,
        currentPage: state.currentPage,
        hasMore: state.hasMore,
      );
      final listUri = Uri.parse('${Api.adminUrl}/expenses').replace(
        queryParameters: {
          'page': '$page',
          if (category.isNotEmpty) 'category': category,
        },
      );
      final reportUri = Uri.parse('${Api.adminUrl}/expenses/report')
          .replace(queryParameters: {'period': period});
      final responses = await Future.wait([
        DioServices.getApi(url: '$listUri'),
        if (page == 1) DioServices.getApi(url: '$reportUri'),
      ]);
      final listResponse = responses.first;
      if (!DioServices.isSuccess(listResponse.$1)) {
        _fail(DioServices.errorMessage(listResponse.$2), category, period);
        return false;
      }
      var report = state.report;
      if (page == 1) {
        final reportResponse = responses.last;
        if (!DioServices.isSuccess(reportResponse.$1)) {
          _fail(DioServices.errorMessage(reportResponse.$2), category, period);
          return false;
        }
        report = ExpenseReport.fromJson(reportResponse.$2);
      }
      final pageExpenses = toMapList(listResponse.$2['data'])
          .map(Expense.fromJson)
          .toList();
      final meta = PageMeta.fromJson(listResponse.$2['meta']);
      state = ExpenseAvailable(
        successMessage: '',
        errorMessage: '',
        expenses: page == 1
            ? pageExpenses
            : [...state.expenses, ...pageExpenses],
        report: report,
        category: category,
        period: period,
        currentPage: meta.currentPage,
        hasMore: meta.hasMore,
      );
      return true;
    } catch (e) {
      log('fetchExpenses error: $e');
      _fail('$e', category, period);
      return false;
    }
  }

  Future<ActionResult> saveExpense({
    required int? expenseId,
    required String title,
    required String category,
    required String amount,
    required DateTime spentOn,
    required String notes,
  }) {
    final body = {
      'title': title.trim(),
      'category': category,
      'amount': amount.trim(),
      'spent_on': Formatters.apiDate(spentOn),
      'notes': notes.trim().isEmpty ? null : notes.trim(),
    };
    return _run(
      expenseId == null
          ? DioServices.postJsonApi(url: '${Api.adminUrl}/expenses', body: body)
          : DioServices.putJsonApi(
              url: '${Api.adminUrl}/expenses/$expenseId',
              body: body,
            ),
      expenseId == null ? 'Expense added.' : 'Expense updated.',
    );
  }

  Future<ActionResult> deleteExpense(int expenseId) => _run(
    DioServices.deleteJsonApi(url: '${Api.adminUrl}/expenses/$expenseId'),
    'Expense deleted.',
  );

  Future<ActionResult> _run(
    Future<(int, Map<String, dynamic>)> request,
    String successMessage,
  ) async {
    try {
      final response = await request;
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
        );
      }
      await fetchExpenses();
      return (isSuccess: true, message: successMessage);
    } catch (e) {
      log('expense action error: $e');
      return (isSuccess: false, message: '$e');
    }
  }
}
