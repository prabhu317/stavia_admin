import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/models/room.dart';
import 'package:stavia_admin/rooms/riverpod/room_state.dart';

class TariffsScreen extends ConsumerWidget {
  const TariffsScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _TariffFormSheet(),
    );
    if (message != null && context.mounted) {
      showAppSnackBar(context, message);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Tariff tariff,
  ) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Delete ${tariff.name}?',
      message: 'Rooms using this tariff will be left without one.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!isConfirmed) {
      return;
    }
    final result = await ref
        .read(roomProvider.notifier)
        .deleteTariff(tariff.id);
    if (context.mounted) {
      showAppSnackBar(context, result.message, isError: !result.isSuccess);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tariffs = ref.watch(roomProvider).tariffs;

    return Scaffold(
      appBar: AppBar(title: const Text('Tariffs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Add tariff'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          if (tariffs.isEmpty)
            const EmptyState(text: 'No tariffs yet.')
          else
            for (final tariff in tariffs) ...[
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tariff.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            [
                              '${Formatters.money(tariff.monthlyRent)} a month',
                              if (tariff.sharing != null)
                                '${tariff.sharing} sharing',
                              '${tariff.residentsCount} resident(s)',
                            ].join(' · '),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.zinc500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: tariff.isInUse
                          ? null
                          : () => _delete(context, ref, tariff),
                      tooltip: tariff.isInUse
                          ? 'Residents pay this tariff'
                          : 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.red600,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _TariffFormSheet extends ConsumerStatefulWidget {
  const _TariffFormSheet();

  @override
  ConsumerState<_TariffFormSheet> createState() => _TariffFormSheetState();
}

class _TariffFormSheetState extends ConsumerState<_TariffFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _sharingController = TextEditingController();
  final _amountController = TextEditingController();
  String _errorMessage = '';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _sharingController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String? _validateSharing(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final sharing = int.tryParse(value.trim());
    if (sharing == null || sharing < 1 || sharing > 12) {
      return 'Enter 1 to 12, or leave it empty.';
    }
    return null;
  }

  String? _validateAmount(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || amount < 0) {
      return 'Please enter the monthly rent.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = '';
    });
    final result = await ref
        .read(roomProvider.notifier)
        .addTariff(
          name: _nameController.text,
          sharing: int.tryParse(_sharingController.text.trim()),
          amount: _amountController.text,
        );
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result.message);
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add tariff', style: AppTheme.serif(fontSize: 20)),
            const SizedBox(height: 16),
            FormErrorText(_errorMessage),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Two sharing AC',
              ),
              validator: (value) =>
                  Validators.filled(value, 'Please enter a name.'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Monthly rent (₹)',
                    ),
                    validator: _validateAmount,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _sharingController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Sharing (optional)',
                    ),
                    validator: _validateSharing,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LoadingButton(
              label: 'Add tariff',
              isLoading: _isSaving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
