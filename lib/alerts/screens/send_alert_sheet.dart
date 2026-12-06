import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/alerts/riverpod/alert_state.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/models/sent_alert.dart';

class SendAlertSheet extends ConsumerStatefulWidget {
  const SendAlertSheet({super.key});

  @override
  ConsumerState<SendAlertSheet> createState() => _SendAlertSheetState();
}

class _SendAlertSheetState extends ConsumerState<SendAlertSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  List<AlertRecipient>? _recipients;
  int? _residentId;
  String _errorMessage = '';
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadRecipients();
  }

  Future<void> _loadRecipients() async {
    final recipients = await ref.read(alertProvider.notifier).fetchRecipients();
    if (mounted) {
      setState(() => _recipients = recipients);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isSending = true;
      _errorMessage = '';
    });
    final result = await ref
        .read(alertProvider.notifier)
        .sendAlert(
          residentId: _residentId,
          title: _titleController.text,
          body: _bodyController.text,
        );
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result.message);
      return;
    }
    setState(() {
      _isSending = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipients = _recipients;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: recipients == null
          ? const SizedBox(height: 200, child: LoadingView())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Send alert', style: AppTheme.serif(fontSize: 20)),
                    const SizedBox(height: 4),
                    const Text(
                      'Residents see it in the app and get a notification.',
                    ),
                    const SizedBox(height: 16),
                    FormErrorText(_errorMessage),
                    DropdownButtonFormField<int?>(
                      initialValue: _residentId,
                      decoration: const InputDecoration(labelText: 'Send to'),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                            'All active residents (${recipients.length})',
                          ),
                        ),
                        for (final recipient in recipients)
                          DropdownMenuItem(
                            value: recipient.id,
                            child: Text(recipient.name),
                          ),
                      ],
                      onChanged: (residentId) =>
                          setState(() => _residentId = residentId),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _titleController,
                      maxLength: 120,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (value) =>
                          Validators.filled(value, 'Please enter a title.'),
                    ),
                    TextFormField(
                      controller: _bodyController,
                      maxLength: 1000,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          Validators.filled(value, 'Please enter a message.'),
                    ),
                    const SizedBox(height: 12),
                    LoadingButton(
                      label: 'Send',
                      isLoading: _isSending,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
