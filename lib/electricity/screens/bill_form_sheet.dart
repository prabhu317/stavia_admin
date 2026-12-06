import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/month_switcher.dart';
import 'package:stavia_admin/electricity/riverpod/electricity_state.dart';
import 'package:stavia_admin/models/electricity.dart';
import 'package:stavia_admin/models/room.dart';

class BillFormSheet extends ConsumerStatefulWidget {
  const BillFormSheet({this.bill, super.key});

  final ElectricityBill? bill;

  @override
  ConsumerState<BillFormSheet> createState() => _BillFormSheetState();
}

class _BillFormSheetState extends ConsumerState<BillFormSheet> {
  static final _monthLabel = DateFormat('MMMM y');

  final _formKey = GlobalKey<FormState>();
  late final _amountController = TextEditingController(
    text: widget.bill == null ? '' : _plainAmount(widget.bill!.amount),
  );
  late DateTime _month = widget.bill?.month ?? _previousMonth();
  late int? _roomId = widget.bill?.roomId;
  List<Room>? _rooms;
  String _errorMessage = '';
  bool _isSaving = false;

  bool get _isEditing => widget.bill != null;

  static DateTime _previousMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month - 1);
  }

  static String _plainAmount(double amount) =>
      amount % 1 == 0 ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    final rooms = await ref
        .read(electricityProvider.notifier)
        .fetchRoomChoices();
    if (mounted) {
      setState(() => _rooms = rooms);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || amount <= 0) {
      return 'Please enter the bill amount.';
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
        .read(electricityProvider.notifier)
        .saveBill(
          billId: widget.bill?.id,
          roomId: _roomId!,
          month: _month,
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
    final rooms = _rooms;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: rooms == null
          ? const SizedBox(height: 200, child: LoadingView())
          : Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _isEditing ? 'Edit bill' : 'Add electricity bill',
                    style: AppTheme.serif(fontSize: 20),
                  ),
                  const SizedBox(height: 16),
                  FormErrorText(_errorMessage),
                  DropdownButtonFormField<int>(
                    initialValue: rooms.any((room) => room.id == _roomId)
                        ? _roomId
                        : null,
                    decoration: const InputDecoration(labelText: 'Room'),
                    items: [
                      for (final room in rooms)
                        DropdownMenuItem(
                          value: room.id,
                          child: Text(room.name),
                        ),
                    ],
                    validator: (roomId) =>
                        roomId == null ? 'Please choose a room.' : null,
                    onChanged: (roomId) => setState(() => _roomId = roomId),
                  ),
                  const SizedBox(height: 12),
                  MonthSwitcher(
                    label: _monthLabel.format(_month),
                    onPrevious: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    ),
                    onNext: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Bill amount (₹)',
                    ),
                    validator: _validateAmount,
                  ),
                  const SizedBox(height: 20),
                  LoadingButton(
                    label: _isEditing ? 'Save' : 'Save as draft',
                    isLoading: _isSaving,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
    );
  }
}
