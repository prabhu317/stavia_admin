import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/expenses/riverpod/expense_provider.dart';
import 'package:stavia_admin/models/expense.dart';

final expenseProvider = StateNotifierProvider<ExpenseProvider, ExpenseState>((
  ref,
) {
  return ExpenseProvider();
});

class ExpenseState {
  const ExpenseState({
    required this.successMessage,
    required this.errorMessage,
    this.expenses = const [],
    this.report = const ExpenseReport(),
    this.category = '',
    this.period = 'this_month',
    this.currentPage = 1,
    this.hasMore = false,
  });

  final String successMessage;
  final String errorMessage;
  final List<Expense> expenses;
  final ExpenseReport report;
  final String category;
  final String period;
  final int currentPage;
  final bool hasMore;
}

class ExpenseInitial extends ExpenseState {
  const ExpenseInitial() : super(successMessage: '', errorMessage: '');
}

class ExpenseStateLoading extends ExpenseState {
  const ExpenseStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.expenses,
    super.report,
    super.category,
    super.period,
    super.currentPage,
    super.hasMore,
  });
}

class ExpenseAvailable extends ExpenseState {
  const ExpenseAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.expenses,
    super.report,
    super.category,
    super.period,
    super.currentPage,
    super.hasMore,
  });
}

class ExpenseNotAvailable extends ExpenseState {
  const ExpenseNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.expenses,
    super.report,
    super.category,
    super.period,
    super.currentPage,
    super.hasMore,
  });
}
