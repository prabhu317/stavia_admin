import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/page_header.dart';
import 'package:stavia_admin/core/widgets/stat_card.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/dashboard/riverpod/dashboard_state.dart';
import 'package:stavia_admin/models/dashboard_summary.dart';
import 'package:stavia_admin/models/resident.dart';
import 'package:stavia_admin/residents/screens/resident_detail_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({
    required this.onOpenResidents,
    required this.onOpenPayments,
    required this.onOpenIssues,
    super.key,
  });

  final VoidCallback onOpenResidents;
  final VoidCallback onOpenPayments;
  final VoidCallback onOpenIssues;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (ref.read(dashboardProvider) is DashboardInitial) {
        ref.read(dashboardProvider.notifier).fetchDashboard();
      }
    });
  }

  Future<void> _openResident(int residentId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResidentDetailScreen(residentId: residentId),
      ),
    );
    if (mounted) {
      await ref.read(dashboardProvider.notifier).fetchDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);
    final summary = dashboardState.summary;

    return RefreshIndicator(
      color: AppColors.forest800,
      onRefresh: () => ref.read(dashboardProvider.notifier).fetchDashboard(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const PageHeader(
            title: 'Dashboard',
            subtitle: 'Occupancy, this month\'s money and things to act on',
          ),
          const SizedBox(height: 16),
          if (summary == null && dashboardState is DashboardNotAvailable)
            ErrorView(
              message: dashboardState.errorMessage,
              onRetry: () =>
                  ref.read(dashboardProvider.notifier).fetchDashboard(),
            )
          else if (summary == null)
            const LoadingView()
          else ...[
            _SummaryStats(summary: summary),
            const SizedBox(height: 20),
            _PendingResidents(
              residents: summary.pendingResidents,
              onOpenResident: _openResident,
              onViewAll: widget.onOpenResidents,
            ),
            const SizedBox(height: 20),
            _OverduePayments(
              summary: summary,
              onViewAll: widget.onOpenPayments,
            ),
            const SizedBox(height: 20),
            _OpenIssues(summary: summary, onViewAll: widget.onOpenIssues),
            const SizedBox(height: 20),
            _Vacancies(vacancies: summary.vacancies),
          ],
        ],
      ),
    );
  }
}

class _SummaryStats extends StatelessWidget {
  const _SummaryStats({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return StatGrid(
      children: [
        StatCard(
          label: 'Active residents',
          value: '${summary.activeResidents}',
          icon: Icons.people_outline,
        ),
        StatCard(
          label: 'Free beds',
          value: '${summary.freeBeds} / ${summary.beds}',
          icon: Icons.bed_outlined,
          tone: StatTone.sky,
        ),
        StatCard(
          label: 'Collected this month',
          value: Formatters.money(summary.collectedThisMonth),
          icon: Icons.account_balance_wallet_outlined,
          tone: StatTone.gold,
        ),
        StatCard(
          label: 'Outstanding',
          value: Formatters.money(summary.outstandingThisMonth),
          icon: Icons.schedule,
          tone: StatTone.red,
        ),
      ],
    );
  }
}

class _DashboardSection extends StatelessWidget {
  const _DashboardSection({
    required this.title,
    required this.emptyText,
    required this.children,
    this.onViewAll,
  });

  final String title;
  final String emptyText;
  final List<Widget> children;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          title,
          trailing: onViewAll == null
              ? null
              : TextButton(onPressed: onViewAll, child: const Text('View all')),
        ),
        const SizedBox(height: 8),
        if (children.isEmpty)
          Text(emptyText, style: const TextStyle(color: AppColors.zinc500))
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var index = 0; index < children.length; index++) ...[
                  if (index > 0) const Divider(),
                  children[index],
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _PendingResidents extends StatelessWidget {
  const _PendingResidents({
    required this.residents,
    required this.onOpenResident,
    required this.onViewAll,
  });

  final List<Resident> residents;
  final ValueChanged<int> onOpenResident;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return _DashboardSection(
      title: 'Waiting for approval',
      emptyText: 'Nobody is waiting for approval.',
      onViewAll: onViewAll,
      children: [
        for (final resident in residents)
          ListTile(
            title: Text(resident.name),
            subtitle: Text(
              resident.onboardingCompleted
                  ? 'Details submitted · ${resident.phone}'
                  : 'Has not finished onboarding · ${resident.phone}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpenResident(resident.id),
          ),
      ],
    );
  }
}

class _OverduePayments extends StatelessWidget {
  const _OverduePayments({required this.summary, required this.onViewAll});

  final DashboardSummary summary;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return _DashboardSection(
      title: 'Overdue rent',
      emptyText: 'No overdue bills.',
      onViewAll: onViewAll,
      children: [
        for (final payment in summary.overduePayments)
          ListTile(
            title: Text(payment.residentName),
            subtitle: Text(
              '${payment.billingPeriodLabel} · due ${Formatters.date(payment.dueDate, 'd MMM')}',
            ),
            trailing: Text(
              Formatters.money(payment.remaining),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.red600,
              ),
            ),
          ),
      ],
    );
  }
}

class _OpenIssues extends StatelessWidget {
  const _OpenIssues({required this.summary, required this.onViewAll});

  final DashboardSummary summary;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return _DashboardSection(
      title: 'Open issues',
      emptyText: 'No open issues.',
      onViewAll: onViewAll,
      children: [
        for (final issue in summary.recentIssues)
          ListTile(
            title: Text(issue.title),
            subtitle: Text(issue.resident),
            trailing: StatusBadge(
              label: issue.priority.label,
              tone: BadgeTone.issuePriority(issue.priority.value),
            ),
          ),
      ],
    );
  }
}

class _Vacancies extends StatelessWidget {
  const _Vacancies({required this.vacancies});

  final List<Vacancy> vacancies;

  @override
  Widget build(BuildContext context) {
    return _DashboardSection(
      title: 'Free and soon-free beds',
      emptyText: 'Every bed is taken.',
      children: [
        for (final vacancy in vacancies)
          ListTile(
            title: Text('${vacancy.room} / ${vacancy.bed}'),
            subtitle: Text(
              vacancy.freeFrom == null
                  ? 'Free now'
                  : 'Free from ${Formatters.date(vacancy.freeFrom)} · ${vacancy.currentResident}',
            ),
            trailing: vacancy.monthlyRent == null
                ? null
                : Text(Formatters.money(vacancy.monthlyRent!)),
          ),
      ],
    );
  }
}
