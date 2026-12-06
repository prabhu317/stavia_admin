import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/expenses/expense_categories.dart';
import 'package:stavia_admin/expenses/riverpod/expense_state.dart';
import 'package:stavia_admin/models/expense.dart';

class ExpenseFormSheet extends ConsumerStatefulWidget {
  const ExpenseFormSheet({this.expense, super.key});

  final Expense? expense;

  @override
  ConsumerState<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends ConsumerState<ExpenseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.expense?.title ?? '',
  );
  late final _amountController = TextEditingController(
    text: widget.expense == null ? '' : _plainAmount(widget.expense!.amount),
  );
  late final _notesController = TextEditingController(
    text: widget.expense?.notes ?? '',
  );
  late String _category =
      widget.expense?.category.value ?? expenseCategories.first.value;
  late DateTime _spentOn = widget.expense?.spentOn ?? DateTime.now();
  String _errorMessage = '';
  bool _isSaving = false;

  bool get _isEditing => widget.expense != null;

  static String _plainAmount(double amount) =>
      amount % 1 == 0 ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || amount <= 0) {
      return 'Please enter the amount spent.';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _spentOn,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _spentOn = picked);
    }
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
        .read(expenseProvider.notifier)
        .saveExpense(
          expenseId: widget.expense?.id,
          title: _titleController.text,
          category: _category,
          amount: _amountController.text,
          spentOn: _spentOn,
          notes: _notesController.text,
        );
    _finish(result.isSuccess, result.message);
  }

  Future<void> _delete() async {
    final expense = widget.expense!;
    final isConfirmed = await confirmAction(
      context,
      title: 'Delete this expense?',
      message:
          '${expense.title} (${Formatters.money(expense.amount)}) will be removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!isConfirmed) {
      return;
    }
    setState(() => _isSaving = true);
    final result = await ref
        .read(expenseProvider.notifier)
        .deleteExpense(expense.id);
    _finish(result.isSuccess, result.message);
  }

  void _finish(bool isSuccess, String message) {
    if (!mounted) {
      return;
    }
    if (isSuccess) {
      Navigator.of(context).pop(message);
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = message;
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
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit expense' : 'Add expense',
                style: AppTheme.serif(fontSize: 20),
              ),
              const SizedBox(height: 16),
              FormErrorText(_errorMessage),
              TextFormField(
                controller: _titleController,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'What was it for?',
                ),
                validator: (value) => Validators.filled(
                  value,
                  'Please say what the expense was for.',
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount (₹)',
                      ),
                      validator: _validateAmount,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event),
                      label: Text(Formatters.date(_spentOn)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final category in expenseCategories)
                    DropdownMenuItem(
                      value: category.value,
                      child: Text(category.label),
                    ),
                ],
                onChanged: (category) =>
                    setState(() => _category = category ?? _category),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLength: 255,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              LoadingButton(
                label: _isEditing ? 'Save' : 'Add expense',
                isLoading: _isSaving,
                onPressed: _submit,
              ),
              if (_isEditing) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _isSaving ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete expense'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.red600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
