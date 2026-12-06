import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/core/widgets/info_row.dart';
import 'package:stavia_admin/core/widgets/stat_card.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/expenses/expense_categories.dart';
import 'package:stavia_admin/expenses/riverpod/expense_state.dart';
import 'package:stavia_admin/expenses/screens/expense_form_sheet.dart';
import 'package:stavia_admin/models/expense.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  static const _periods = [
    FilterOption('this_month', 'This month'),
    FilterOption('last_month', 'Last month'),
    FilterOption('this_year', 'This year'),
    FilterOption('all', 'All time'),
  ];
  static const _categoryFilters = [
    FilterOption('', 'All'),
    ...expenseCategories,
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(expenseProvider.notifier).fetchExpenses());
  }

  Future<void> _openForm([Expense? expense]) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ExpenseFormSheet(expense: expense),
    );
    if (message != null && mounted) {
      showAppSnackBar(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseState = ref.watch(expenseProvider);
    final report = expenseState.report;
    final isFirstLoad =
        expenseState is ExpenseInitial ||
        (expenseState is ExpenseStateLoading && expenseState.expenses.isEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: RefreshIndicator(
        color: AppColors.forest800,
        onRefresh: () => ref.read(expenseProvider.notifier).fetchExpenses(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            FilterChips(
              options: _periods,
              selected: expenseState.period,
              onSelected: (period) => ref
                  .read(expenseProvider.notifier)
                  .fetchExpenses(period: period),
            ),
            const SizedBox(height: 12),
            _ProfitAndLossCard(profitAndLoss: report.profitAndLoss),
            const SizedBox(height: 12),
            StatGrid(
              children: [
                StatCard(
                  label: 'This month',
                  value: Formatters.money(report.thisMonth),
                  hint: _changeHint(report),
                  icon: Icons.receipt_long_outlined,
                  tone: StatTone.gold,
                ),
                StatCard(
                  label: 'Last 7 days',
                  value: Formatters.money(report.lastSevenDays),
                  hint: '${Formatters.money(report.dailyAverage)} a day',
                  icon: Icons.date_range_outlined,
                  tone: StatTone.sky,
                ),
              ],
            ),
            if (report.categoryBreakdown.isNotEmpty) ...[
              const SizedBox(height: 12),
              _CategoryBreakdownCard(totals: report.categoryBreakdown),
            ],
            const SizedBox(height: 20),
            FilterChips(
              options: _categoryFilters,
              selected: expenseState.category,
              onSelected: (category) => ref
                  .read(expenseProvider.notifier)
                  .fetchExpenses(category: category),
            ),
            const SizedBox(height: 12),
            if (isFirstLoad)
              const LoadingView()
            else if (expenseState is ExpenseNotAvailable &&
                expenseState.expenses.isEmpty)
              ErrorView(
                message: expenseState.errorMessage,
                onRetry: () =>
                    ref.read(expenseProvider.notifier).fetchExpenses(),
              )
            else if (expenseState.expenses.isEmpty)
              const EmptyState(text: 'No expenses recorded here yet.')
            else ...[
              for (final expense in expenseState.expenses) ...[
                _ExpenseCard(expense: expense, onTap: () => _openForm(expense)),
                const SizedBox(height: 10),
              ],
              if (expenseState.hasMore)
                LoadMoreButton(
                  isLoading: expenseState is ExpenseStateLoading,
                  onPressed: () =>
                      ref.read(expenseProvider.notifier).loadMore(),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static String? _changeHint(ExpenseReport report) {
    final change = report.changePercent;
    if (change == null) {
      return null;
    }
    final direction = change >= 0 ? 'up' : 'down';
    return '$direction ${change.abs().toStringAsFixed(1)}% on last month';
  }
}

class _ProfitAndLossCard extends StatelessWidget {
  const _ProfitAndLossCard({required this.profitAndLoss});

  final ProfitAndLoss profitAndLoss;

  @override
  Widget build(BuildContext context) {
    final isProfit = profitAndLoss.net >= 0;
    final margin = profitAndLoss.margin;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROFIT AND LOSS',
            style: TextStyle(
              fontSize: 10.5,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w500,
              color: AppColors.zinc500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.money(profitAndLoss.net),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: isProfit ? AppColors.forest700 : AppColors.red600,
            ),
          ),
          if (margin != null)
            Text(
              '${margin.toStringAsFixed(1)}% margin',
              style: const TextStyle(fontSize: 12.5, color: AppColors.zinc500),
            ),
          const SizedBox(height: 10),
          InfoRow(label: 'Rent', value: Formatters.money(profitAndLoss.rent)),
          InfoRow(
            label: 'Electricity',
            value: Formatters.money(profitAndLoss.electricity),
          ),
          InfoRow(
            label: 'Income',
            value: Formatters.money(profitAndLoss.income),
            isStrong: true,
          ),
          InfoRow(
            label: 'Expenses',
            value: '− ${Formatters.money(profitAndLoss.expenses)}',
            isStrong: true,
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({required this.totals});

  final List<CategoryTotal> totals;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'LAST 30 DAYS BY CATEGORY',
            style: TextStyle(
              fontSize: 10.5,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w500,
              color: AppColors.zinc500,
            ),
          ),
          const SizedBox(height: 8),
          for (final total in totals)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(total.category.label)),
                      Text(
                        '${Formatters.money(total.total)} · ${total.percent.toStringAsFixed(0)}%',
                        style: const TextStyle(color: AppColors.zinc600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: total.percent / 100,
                      minHeight: 6,
                      color: BadgeTone.expenseCategory(total.category.value)
                          .foreground,
                      backgroundColor: AppColors.zinc100,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({required this.expense, required this.onTap});

  final Expense expense;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StatusBadge(
                        label: expense.category.label,
                        tone: BadgeTone.expenseCategory(expense.category.value),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Formatters.date(expense.spentOn),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.zinc500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              Formatters.money(expense.amount),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
