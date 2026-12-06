import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/electricity/riverpod/electricity_state.dart';
import 'package:stavia_admin/models/electricity.dart';

class UnpaidSharesScreen extends ConsumerStatefulWidget {
  const UnpaidSharesScreen({super.key});

  @override
  ConsumerState<UnpaidSharesScreen> createState() => _UnpaidSharesScreenState();
}

class _UnpaidSharesScreenState extends ConsumerState<UnpaidSharesScreen> {
  List<ElectricityShare>? _shares;
  String _errorMessage = '';
  final Set<int> _busyShareIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorMessage = '');
    final result = await ref
        .read(electricityProvider.notifier)
        .fetchUnpaidShares();
    if (!mounted) {
      return;
    }
    setState(() {
      _shares = result.isSuccess ? result.shares : _shares;
      _errorMessage = result.message;
    });
  }

  Future<void> _markPaid(ElectricityShare share) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Mark as paid?',
      message:
          '${share.residentName} paid her ${Formatters.money(share.amount)} share for ${share.billingMonthLabel} separately.',
      confirmLabel: 'Mark paid',
    );
    if (!isConfirmed) {
      return;
    }
    setState(() => _busyShareIds.add(share.id));
    final result = await ref
        .read(electricityProvider.notifier)
        .markSharePaid(share.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _busyShareIds.remove(share.id);
      if (result.isSuccess) {
        _shares = [...?_shares]..removeWhere((item) => item.id == share.id);
      }
    });
    showAppSnackBar(context, result.message, isError: !result.isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final shares = _shares;

    return Scaffold(
      appBar: AppBar(title: const Text('Unpaid shares')),
      body: RefreshIndicator(
        color: AppColors.forest800,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (shares == null && _errorMessage.isEmpty)
              const LoadingView()
            else if (shares == null)
              ErrorView(message: _errorMessage, onRetry: _load)
            else if (shares.isEmpty)
              const EmptyState(text: 'Every electricity share is paid.')
            else
              for (final share in shares) ...[
                AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              share.residentName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${share.roomName} · ${share.billingMonthLabel}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.zinc500,
                              ),
                            ),
                            Text(
                              Formatters.money(share.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.red600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _busyShareIds.contains(share.id)
                            ? null
                            : () => _markPaid(share),
                        child: const Text('Mark paid'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}
