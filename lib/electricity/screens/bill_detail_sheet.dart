import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/models/action_result.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/callout.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/electricity/riverpod/electricity_state.dart';
import 'package:stavia_admin/models/electricity.dart';

class BillDetailSheet extends ConsumerStatefulWidget {
  const BillDetailSheet({
    required this.billId,
    required this.onEdit,
    super.key,
  });

  final int billId;
  final ValueChanged<ElectricityBill> onEdit;

  @override
  ConsumerState<BillDetailSheet> createState() => _BillDetailSheetState();
}

class _BillDetailSheetState extends ConsumerState<BillDetailSheet> {
  ElectricityBill? _bill;
  String _errorMessage = '';
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorMessage = '');
    final result = await ref
        .read(electricityProvider.notifier)
        .fetchBill(widget.billId);
    if (!mounted) {
      return;
    }
    setState(() {
      _bill = result.bill;
      _errorMessage = result.message;
    });
  }

  void _edit(ElectricityBill bill) {
    Navigator.of(context).pop();
    widget.onEdit(bill);
  }

  Future<void> _finalize(ElectricityBill bill) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Finalize this bill?',
      message:
          '${Formatters.money(bill.amount)} will be split equally between the active residents of ${bill.roomName} and added to their open rent bills. A finalized bill cannot be changed.',
      confirmLabel: 'Finalize',
    );
    if (!isConfirmed) {
      return;
    }
    setState(() => _isBusy = true);
    final result = await ref
        .read(electricityProvider.notifier)
        .finalize(bill.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _isBusy = false;
      _bill = result.bill ?? _bill;
    });
    showAppSnackBar(context, result.message, isError: !result.isSuccess);
  }

  Future<void> _delete(ElectricityBill bill) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Delete this bill?',
      message:
          '${bill.roomName}\'s ${bill.billingMonthLabel} bill will be removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!isConfirmed) {
      return;
    }
    setState(() => _isBusy = true);
    _closeOrShow(
      await ref.read(electricityProvider.notifier).deleteBill(bill.id),
    );
  }

  Future<void> _markPaid(ElectricityShare share) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Mark as paid?',
      message:
          '${share.residentName} paid her ${Formatters.money(share.amount)} share separately.',
      confirmLabel: 'Mark paid',
    );
    if (!isConfirmed) {
      return;
    }
    setState(() => _isBusy = true);
    final result = await ref
        .read(electricityProvider.notifier)
        .markSharePaid(share.id);
    if (!mounted) {
      return;
    }
    setState(() => _isBusy = false);
    showAppSnackBar(context, result.message, isError: !result.isSuccess);
    if (result.isSuccess) {
      await _load();
    }
  }

  void _closeOrShow(ActionResult result) {
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result.message);
      return;
    }
    setState(() => _isBusy = false);
    showAppSnackBar(context, result.message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final bill = _bill;
    if (bill == null) {
      return SizedBox(
        height: 240,
        child: _errorMessage.isEmpty
            ? const LoadingView()
            : ErrorView(message: _errorMessage, onRetry: _load),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    bill.roomName,
                    style: AppTheme.serif(fontSize: 20),
                  ),
                ),
                StatusBadge(
                  label: bill.status.label,
                  tone: BadgeTone.electricityStatus(bill.status.value),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${bill.billingMonthLabel} · ${Formatters.money(bill.amount)}',
              style: const TextStyle(color: AppColors.zinc500),
            ),
            const SizedBox(height: 16),
            if (bill.isDraft) ...[
              const Callout(
                icon: Icons.info_outline,
                tone: CalloutTone.amber,
                text: 'This bill is a draft. Finalize it to split it between the room\'s residents and add each share to her rent bill.',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isBusy ? null : () => _delete(bill),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isBusy ? null : () => _edit(bill),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _isBusy ? null : () => _finalize(bill),
                icon: const Icon(Icons.call_split),
                label: const Text('Finalize and split'),
              ),
            ] else ...[
              const Text(
                'Shares',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              for (final share in bill.shares)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(share.residentName),
                  subtitle: Text(
                    share.isPaid
                        ? 'Paid ${Formatters.date(share.paidAt)}'
                        : (share.isBilled
                              ? 'On her rent bill'
                              : 'Not billed yet'),
                  ),
                  trailing: share.isPaid
                      ? Text(Formatters.money(share.amount))
                      : TextButton(
                          onPressed: _isBusy ? null : () => _markPaid(share),
                          child: Text(
                            'Mark ${Formatters.money(share.amount)} paid',
                          ),
                        ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
