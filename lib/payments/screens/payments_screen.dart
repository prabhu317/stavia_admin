import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/core/widgets/info_row.dart';
import 'package:stavia_admin/core/widgets/month_switcher.dart';
import 'package:stavia_admin/core/widgets/page_header.dart';
import 'package:stavia_admin/core/widgets/stat_card.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/models/payment.dart';
import 'package:stavia_admin/payments/riverpod/payment_provider.dart';
import 'package:stavia_admin/payments/riverpod/payment_state.dart';
import 'package:stavia_admin/payments/screens/record_payment_sheet.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  static final _monthLabel = DateFormat('MMMM y');
  static const _statusFilters = [
    FilterOption('', 'All'),
    FilterOption('due', 'Due'),
    FilterOption('overdue', 'Overdue'),
    FilterOption('paid', 'Paid'),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (ref.read(paymentProvider) is PaymentInitial) {
        ref.read(paymentProvider.notifier).fetchPayments();
      }
    });
  }

  void _changeMonth(int monthsToAdd) {
    final month = ref.read(paymentProvider).month;
    ref
        .read(paymentProvider.notifier)
        .fetchPayments(month: DateTime(month.year, month.month + monthsToAdd));
  }

  void _showResult(PaymentResult result) {
    if (!mounted || result.message.isEmpty) {
      return;
    }
    showAppSnackBar(context, result.message, isError: !result.isSuccess);
  }

  Future<void> _generateMonthlyRent() async {
    final month = _monthLabel.format(ref.read(paymentProvider).month);
    final isConfirmed = await confirmAction(
      context,
      title: 'Generate rent for $month?',
      message:
          'This creates the rent bill for every active resident who does not have one for $month yet, and tells them in the app.',
      confirmLabel: 'Generate',
    );
    if (isConfirmed) {
      _showResult(
        await ref.read(paymentProvider.notifier).generateMonthlyRent(),
      );
    }
  }

  Future<void> _record(Payment payment, List<String> methods) async {
    final result = await showModalBottomSheet<PaymentResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RecordPaymentSheet(payment: payment, methods: methods),
    );
    if (result != null) {
      _showResult(result);
    }
  }

  Future<void> _markUnpaid(Payment payment) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Mark as unpaid?',
      message:
          'This clears the ${Formatters.money(payment.paidAmount)} recorded for ${payment.residentName}.',
      confirmLabel: 'Mark unpaid',
      isDestructive: true,
    );
    if (isConfirmed) {
      _showResult(
        await ref.read(paymentProvider.notifier).markUnpaid(payment.id),
      );
    }
  }

  Future<void> _delete(Payment payment) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Delete this bill?',
      message:
          '${payment.residentName}\'s ${payment.billingPeriodLabel} bill will be removed. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (isConfirmed) {
      _showResult(
        await ref.read(paymentProvider.notifier).deleteBill(payment.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = ref.watch(paymentProvider);
    final totals = paymentState.totals;
    final isFirstLoad =
        paymentState is PaymentInitial ||
        (paymentState is PaymentStateLoading && paymentState.payments.isEmpty);

    return RefreshIndicator(
      color: AppColors.forest800,
      onRefresh: () => ref.read(paymentProvider.notifier).fetchPayments(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PageHeader(
            title: 'Payments',
            subtitle: 'Rent, extra fees and electricity for the month',
            action: FilledButton.tonalIcon(
              onPressed: _generateMonthlyRent,
              icon: const Icon(Icons.autorenew),
              label: const Text('Generate monthly rent'),
            ),
          ),
          const SizedBox(height: 16),
          MonthSwitcher(
            label: _monthLabel.format(paymentState.month),
            onPrevious: () => _changeMonth(-1),
            onNext: () => _changeMonth(1),
          ),
          const SizedBox(height: 12),
          StatGrid(
            children: [
              StatCard(
                label: 'Collected',
                value: Formatters.money(totals.collected),
                icon: Icons.account_balance_wallet_outlined,
              ),
              StatCard(
                label: 'Outstanding',
                value: Formatters.money(totals.outstanding),
                icon: Icons.schedule,
                tone: StatTone.gold,
              ),
              StatCard(
                label: 'Due',
                value: '${totals.due}',
                icon: Icons.event,
                tone: StatTone.amber,
              ),
              StatCard(
                label: 'Overdue',
                value: '${totals.overdue}',
                icon: Icons.warning_amber_outlined,
                tone: StatTone.red,
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilterChips(
            options: _statusFilters,
            selected: paymentState.status,
            onSelected: (status) => ref
                .read(paymentProvider.notifier)
                .fetchPayments(status: status),
          ),
          const SizedBox(height: 12),
          if (isFirstLoad)
            const LoadingView()
          else if (paymentState is PaymentNotAvailable &&
              paymentState.payments.isEmpty)
            ErrorView(
              message: paymentState.errorMessage,
              onRetry: () => ref.read(paymentProvider.notifier).fetchPayments(),
            )
          else if (paymentState.payments.isEmpty)
            const EmptyState(
              text: 'No bills for this month yet. Use "Generate monthly rent" to bill all active residents.',
            )
          else ...[
            for (final payment in paymentState.payments) ...[
              _PaymentCard(
                payment: payment,
                onRecord: () => _record(payment, paymentState.methods),
                onMarkUnpaid: () => _markUnpaid(payment),
                onDelete: () => _delete(payment),
              ),
              const SizedBox(height: 10),
            ],
            if (paymentState.hasMore)
              LoadMoreButton(
                isLoading: paymentState is PaymentStateLoading,
                onPressed: () => ref.read(paymentProvider.notifier).loadMore(),
              ),
          ],
        ],
      ),
    );
  }
}

enum _PaymentMenuAction { markUnpaid, delete }

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.onRecord,
    required this.onMarkUnpaid,
    required this.onDelete,
  });

  final Payment payment;
  final VoidCallback onRecord;
  final VoidCallback onMarkUnpaid;
  final VoidCallback onDelete;

  void _onMenuSelected(_PaymentMenuAction action) => switch (action) {
    _PaymentMenuAction.markUnpaid => onMarkUnpaid(),
    _PaymentMenuAction.delete => onDelete(),
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.residentName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      [
                        payment.residentCode,
                        if (payment.accommodation.isNotEmpty)
                          payment.accommodation,
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.zinc500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: payment.status.label,
                tone: BadgeTone.paymentStatus(payment.status.value),
              ),
              PopupMenuButton<_PaymentMenuAction>(
                onSelected: _onMenuSelected,
                itemBuilder: (_) => [
                  if (payment.hasPaidSomething)
                    const PopupMenuItem(
                      value: _PaymentMenuAction.markUnpaid,
                      child: Text('Mark as unpaid'),
                    ),
                  const PopupMenuItem(
                    value: _PaymentMenuAction.delete,
                    child: Text(
                      'Delete bill',
                      style: TextStyle(color: AppColors.red600),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              children: [
                const SizedBox(height: 6),
                InfoRow(
                  label: 'Total',
                  value: Formatters.money(payment.total),
                  isStrong: true,
                ),
                InfoRow(
                  label: 'Paid',
                  value: [
                    Formatters.money(payment.paidAmount),
                    if (payment.method.isNotEmpty) payment.method,
                  ].join(' · '),
                ),
                InfoRow(
                  label: 'Due',
                  value: Formatters.date(payment.dueDate, 'd MMM'),
                ),
                if (payment.hasRemaining) ...[
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: onRecord,
                    child: Text(
                      'Record payment · ${Formatters.money(payment.remaining)} left',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
