import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/issues/riverpod/issue_state.dart';
import 'package:stavia_admin/models/issue.dart';

class ManageIssueSheet extends ConsumerStatefulWidget {
  const ManageIssueSheet({required this.issue, super.key});

  final Issue issue;

  @override
  ConsumerState<ManageIssueSheet> createState() => _ManageIssueSheetState();
}

class _ManageIssueSheetState extends ConsumerState<ManageIssueSheet> {
  static const _statuses = [
    FilterOption('open', 'Open'),
    FilterOption('in_progress', 'In progress'),
    FilterOption('resolved', 'Resolved'),
  ];
  static const _priorities = [
    FilterOption('low', 'Low'),
    FilterOption('medium', 'Medium'),
    FilterOption('high', 'High'),
  ];

  late String _status = widget.issue.status.value;
  late String _priority = widget.issue.priority.value;
  late final _responseController = TextEditingController(
    text: widget.issue.adminResponse,
  );
  String _errorMessage = '';
  bool _isSaving = false;

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSaving = true;
      _errorMessage = '';
    });
    final (isSuccess, message) = await ref
        .read(issueProvider.notifier)
        .updateIssue(
          issueId: widget.issue.id,
          status: _status,
          priority: _priority,
          response: _responseController.text,
        );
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
    final issue = widget.issue;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(issue.title, style: AppTheme.serif(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              '${issue.residentName} · ${issue.category.label}',
              style: const TextStyle(color: AppColors.zinc500),
            ),
            const SizedBox(height: 12),
            Text(issue.description),
            const SizedBox(height: 20),
            FormErrorText(_errorMessage),
            const Text('Status', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            FilterChips(
              options: _statuses,
              selected: _status,
              onSelected: (status) => setState(() => _status = status),
            ),
            const SizedBox(height: 16),
            const Text(
              'Priority',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            FilterChips(
              options: _priorities,
              selected: _priority,
              onSelected: (priority) => setState(() => _priority = priority),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _responseController,
              maxLines: 3,
              maxLength: 1000,
              decoration: const InputDecoration(
                labelText: 'Reply to the resident',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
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
