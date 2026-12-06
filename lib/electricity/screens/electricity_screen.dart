import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/core/widgets/stat_card.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/electricity/riverpod/electricity_state.dart';
import 'package:stavia_admin/electricity/screens/bill_detail_sheet.dart';
import 'package:stavia_admin/electricity/screens/bill_form_sheet.dart';
import 'package:stavia_admin/electricity/screens/unpaid_shares_screen.dart';
import 'package:stavia_admin/models/electricity.dart';

class ElectricityScreen extends ConsumerStatefulWidget {
  const ElectricityScreen({super.key});

  @override
  ConsumerState<ElectricityScreen> createState() => _ElectricityScreenState();
}

class _ElectricityScreenState extends ConsumerState<ElectricityScreen> {
  static const _statusFilters = [
    FilterOption('', 'All'),
    FilterOption('draft', 'Drafts'),
    FilterOption('finalized', 'Finalized'),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(electricityProvider.notifier).fetchBills());
  }

  Future<void> _openForm([ElectricityBill? bill]) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BillFormSheet(bill: bill),
    );
    if (message != null && mounted) {
      showAppSnackBar(context, message);
    }
  }

  Future<void> _openBill(ElectricityBill bill) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BillDetailSheet(billId: bill.id, onEdit: _openForm),
    );
    if (message != null && mounted) {
      showAppSnackBar(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final electricityState = ref.watch(electricityProvider);
    final stats = electricityState.stats;
    final isFirstLoad =
        electricityState is ElectricityInitial ||
        (electricityState is ElectricityStateLoading &&
            electricityState.bills.isEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Electricity')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add bill'),
      ),
      body: RefreshIndicator(
        color: AppColors.forest800,
        onRefresh: () => ref.read(electricityProvider.notifier).fetchBills(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            StatGrid(
              children: [
                StatCard(
                  label: 'Billed',
                  value: Formatters.money(stats.total),
                  hint: '${stats.bills} bills · ${stats.drafts} drafts',
                  icon: Icons.bolt_outlined,
                  tone: StatTone.gold,
                ),
                StatCard(
                  label: 'Collected',
                  value: Formatters.money(stats.paid),
                  icon: Icons.account_balance_wallet_outlined,
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const UnpaidSharesScreen(),
                ),
              ),
              borderRadius: BorderRadius.circular(12),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.schedule, color: AppColors.red600),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${stats.unpaidShares} unpaid shares · ${Formatters.money(stats.unpaid)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilterChips(
              options: _statusFilters,
              selected: electricityState.status,
              onSelected: (status) => ref
                  .read(electricityProvider.notifier)
                  .fetchBills(status: status),
            ),
            const SizedBox(height: 12),
            if (isFirstLoad)
              const LoadingView()
            else if (electricityState is ElectricityNotAvailable &&
                electricityState.bills.isEmpty)
              ErrorView(
                message: electricityState.errorMessage,
                onRetry: () =>
                    ref.read(electricityProvider.notifier).fetchBills(),
              )
            else if (electricityState.bills.isEmpty)
              const EmptyState(
                text: 'No electricity bills yet. Add a room\'s bill, then finalize it to split it between the residents.',
              )
            else ...[
              for (final bill in electricityState.bills) ...[
                _BillCard(bill: bill, onTap: () => _openBill(bill)),
                const SizedBox(height: 10),
              ],
              if (electricityState.hasMore)
                LoadMoreButton(
                  isLoading: electricityState is ElectricityStateLoading,
                  onPressed: () =>
                      ref.read(electricityProvider.notifier).loadMore(),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.bill, required this.onTap});

  final ElectricityBill bill;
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
                    bill.roomName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    [
                      bill.billingMonthLabel,
                      if (!bill.isDraft)
                        '${bill.paidSharesCount}/${bill.sharesCount} shares paid',
                    ].join(' · '),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.zinc500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.money(bill.amount),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                StatusBadge(
                  label: bill.status.label,
                  tone: BadgeTone.electricityStatus(bill.status.value),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
