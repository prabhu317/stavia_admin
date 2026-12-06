import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/callout.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/core/widgets/info_row.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/models/resident.dart';
import 'package:stavia_admin/residents/riverpod/resident_provider.dart';
import 'package:stavia_admin/residents/riverpod/resident_state.dart';
import 'package:stavia_admin/residents/screens/approve_resident_sheet.dart';

class ResidentDetailScreen extends ConsumerStatefulWidget {
  const ResidentDetailScreen({required this.residentId, super.key});

  final int residentId;

  @override
  ConsumerState<ResidentDetailScreen> createState() =>
      _ResidentDetailScreenState();
}

class _ResidentDetailScreenState extends ConsumerState<ResidentDetailScreen> {
  Resident? _resident;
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
        .read(residentProvider.notifier)
        .fetchResident(widget.residentId);
    if (!mounted) {
      return;
    }
    setState(() {
      _resident = result.resident ?? _resident;
      _errorMessage = result.isSuccess ? '' : result.message;
    });
  }

  Future<void> _runAction(
    Future<ResidentResult> Function() action,
    String successMessage,
  ) async {
    setState(() => _isBusy = true);
    final result = await action();
    if (!mounted) {
      return;
    }
    setState(() {
      _isBusy = false;
      _resident = result.resident ?? _resident;
    });
    showAppSnackBar(
      context,
      result.isSuccess ? successMessage : result.message,
      isError: !result.isSuccess,
    );
  }

  Future<void> _approve(Resident resident) async {
    final approved = await showModalBottomSheet<Resident>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ApproveResidentSheet(resident: resident),
    );
    if (approved == null || !mounted) {
      return;
    }
    setState(() => _resident = approved);
    showAppSnackBar(context, '${approved.name} is now an active resident.');
  }

  Future<void> _vacate(Resident resident) async {
    final vacatingDate = await showDatePicker(
      context: context,
      helpText: 'Check-out date',
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (vacatingDate == null || !mounted) {
      return;
    }
    final isConfirmed = await confirmAction(
      context,
      title: 'Check out ${resident.name}?',
      message:
          'Her bed will be freed and she will be marked vacated from ${Formatters.date(vacatingDate)}.',
      confirmLabel: 'Check out',
      isDestructive: true,
    );
    if (!isConfirmed) {
      return;
    }
    await _runAction(
      () => ref
          .read(residentProvider.notifier)
          .vacate(
            residentId: resident.id,
            vacatingDate: Formatters.apiDate(vacatingDate),
          ),
      '${resident.name} has been checked out.',
    );
  }

  Future<void> _reactivate(Resident resident) => _runAction(
    () => ref.read(residentProvider.notifier).reactivate(resident.id),
    'Resident reactivated. Assign her a bed from the website.',
  );

  @override
  Widget build(BuildContext context) {
    final resident = _resident;

    return Scaffold(
      appBar: AppBar(title: Text(resident?.name ?? 'Resident')),
      body: resident == null
          ? (_errorMessage.isEmpty
                ? const LoadingView()
                : ErrorView(message: _errorMessage, onRetry: _load))
          : RefreshIndicator(
              color: AppColors.forest800,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _ResidentHeader(resident: resident),
                  const SizedBox(height: 16),
                  if (resident.isPending && !resident.onboardingCompleted) ...[
                    const Callout(
                      icon: Icons.info_outline,
                      text: 'She has not finished onboarding in the resident app yet.',
                    ),
                    const SizedBox(height: 16),
                  ],
                  _StaySection(resident: resident),
                  const SizedBox(height: 16),
                  _PersonalSection(resident: resident),
                  if (resident.documents.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DocumentsSection(resident: resident),
                  ],
                  const SizedBox(height: 24),
                  if (resident.isPending)
                    FilledButton.icon(
                      onPressed: _isBusy ? null : () => _approve(resident),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve and assign bed'),
                    ),
                  if (resident.isActive)
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : () => _vacate(resident),
                      icon: const Icon(Icons.logout),
                      label: const Text('Check out'),
                    ),
                  if (resident.isVacated)
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : () => _reactivate(resident),
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Reactivate'),
                    ),
                ],
              ),
            ),
    );
  }
}

class _ResidentHeader extends StatelessWidget {
  const _ResidentHeader({required this.resident});

  final Resident resident;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.forest100,
            foregroundColor: AppColors.forest800,
            foregroundImage: resident.photoUrl.isEmpty
                ? null
                : NetworkImage(
                    resident.photoUrl,
                    headers: TokensManagement.headers,
                  ),
            child: Text(
              resident.name.isEmpty ? '?' : resident.name[0].toUpperCase(),
              style: const TextStyle(fontSize: 22),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resident.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  resident.code,
                  style: const TextStyle(color: AppColors.zinc500),
                ),
                const SizedBox(height: 6),
                StatusBadge(
                  label: resident.status.label,
                  tone: BadgeTone.residentStatus(resident.status.value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StaySection extends StatelessWidget {
  const _StaySection({required this.resident});

  final Resident resident;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Stay'),
          const SizedBox(height: 8),
          InfoRow(label: 'Room and bed', value: resident.accommodation),
          InfoRow(
            label: 'Tariff',
            value: resident.tariffName.isEmpty
                ? ''
                : '${resident.tariffName} · ${Formatters.money(resident.monthlyRent)}',
          ),
          InfoRow(
            label: 'Joined',
            value: resident.joiningDate == null
                ? ''
                : Formatters.date(resident.joiningDate),
          ),
          InfoRow(
            label: 'Moving out',
            value: resident.vacatingDate == null
                ? ''
                : Formatters.date(resident.vacatingDate),
          ),
          InfoRow(
            label: 'Advance',
            value: Formatters.money(resident.advanceAmount),
          ),
        ],
      ),
    );
  }
}

class _PersonalSection extends StatelessWidget {
  const _PersonalSection({required this.resident});

  final Resident resident;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Personal details'),
          const SizedBox(height: 8),
          InfoRow(label: 'Phone', value: resident.phone),
          InfoRow(label: 'Email', value: resident.email),
          InfoRow(
            label: 'Date of birth',
            value: resident.dateOfBirth == null
                ? ''
                : Formatters.date(resident.dateOfBirth),
          ),
          InfoRow(label: 'Food', value: resident.foodPreference.label),
          InfoRow(
            label: 'Emergency contact',
            value: resident.emergencyContactPrimary,
          ),
          InfoRow(
            label: 'Second contact',
            value: resident.emergencyContactSecondary,
          ),
        ],
      ),
    );
  }
}

class _DocumentsSection extends StatelessWidget {
  const _DocumentsSection({required this.resident});

  final Resident resident;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Documents'),
          const SizedBox(height: 8),
          for (final document in resident.documents)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    size: 20,
                    color: AppColors.zinc500,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(document.name)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
