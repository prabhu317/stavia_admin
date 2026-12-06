import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/models/payment.dart';
import 'package:stavia_admin/payments/riverpod/payment_state.dart';

class RecordPaymentSheet extends ConsumerStatefulWidget {
  const RecordPaymentSheet({
    required this.payment,
    required this.methods,
    super.key,
  });

  final Payment payment;
  final List<String> methods;

  @override
  ConsumerState<RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends ConsumerState<RecordPaymentSheet> {
  static const _defaultMethod = 'UPI';

  final _formKey = GlobalKey<FormState>();
  late final _amountController = TextEditingController(
    text: _plainAmount(widget.payment.remaining),
  );
  late String _method = widget.methods.contains(_defaultMethod)
      ? _defaultMethod
      : (widget.methods.isEmpty ? _defaultMethod : widget.methods.first);
  String _errorMessage = '';
  bool _isSaving = false;

  static String _plainAmount(double amount) =>
      amount % 1 == 0 ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || amount <= 0) {
      return 'Please enter the amount received.';
    }
    if (amount > widget.payment.remaining) {
      return 'Only ${Formatters.money(widget.payment.remaining)} is left on this bill.';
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
        .read(paymentProvider.notifier)
        .recordPayment(
          paymentId: widget.payment.id,
          amount: _amountController.text,
          method: _method,
        );
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final payment = widget.payment;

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
            Text('Record payment', style: AppTheme.serif(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              '${payment.residentName} · ${payment.billingPeriodLabel} · ${Formatters.money(payment.remaining)} remaining',
              style: const TextStyle(color: AppColors.zinc500),
            ),
            const SizedBox(height: 16),
            FormErrorText(_errorMessage),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount received (₹)',
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _method,
              decoration: const InputDecoration(labelText: 'Method'),
              items: [
                for (final method in widget.methods)
                  DropdownMenuItem(value: method, child: Text(method)),
              ],
              onChanged: (method) =>
                  setState(() => _method = method ?? _method),
            ),
            const SizedBox(height: 20),
            LoadingButton(
              label: 'Save',
              isLoading: _isSaving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
