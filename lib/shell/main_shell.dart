import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/notifications/push_notifications.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/issues/riverpod/issue_state.dart';
import 'package:stavia_admin/issues/screens/manage_issue_sheet.dart';
import 'package:stavia_admin/residents/screens/resident_detail_screen.dart';
import 'package:stavia_admin/core/widgets/app_logo.dart';
import 'package:stavia_admin/dashboard/screens/dashboard_screen.dart';
import 'package:stavia_admin/issues/screens/issues_screen.dart';
import 'package:stavia_admin/more/more_screen.dart';
import 'package:stavia_admin/payments/screens/payments_screen.dart';
import 'package:stavia_admin/residents/screens/residents_screen.dart';

enum ShellTab {
  dashboard('Dashboard', Icons.space_dashboard_outlined, Icons.space_dashboard),
  residents('Residents', Icons.people_outline, Icons.people),
  payments('Payments', Icons.payments_outlined, Icons.payments),
  issues('Issues', Icons.handyman_outlined, Icons.handyman),
  more('More', Icons.grid_view_outlined, Icons.grid_view);

  const ShellTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  ShellTab _currentTab = ShellTab.dashboard;

  @override
  void initState() {
    super.initState();
    PushNotifications.openRequested.addListener(_openFromPush);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromPush());
  }

  @override
  void dispose() {
    PushNotifications.openRequested.removeListener(_openFromPush);
    super.dispose();
  }

  void _selectTab(ShellTab tab) => setState(() => _currentTab = tab);

  void _openFromPush() {
    final target = PushNotifications.openRequested.value;
    if (!mounted || target == null) {
      return;
    }
    PushNotifications.openRequested.value = null;
    switch (target) {
      case ResidentPushTarget(:final residentId):
        _selectTab(ShellTab.residents);
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ResidentDetailScreen(residentId: residentId),
          ),
        );
      case IssuePushTarget(:final issueId):
        _openIssue(issueId);
    }
  }

  Future<void> _openIssue(int issueId) async {
    _selectTab(ShellTab.issues);
    final result = await ref.read(issueProvider.notifier).fetchIssue(issueId);
    final issue = result.issue;
    if (!mounted) {
      return;
    }
    if (issue == null) {
      showAppSnackBar(context, result.message, isError: true);
      return;
    }
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ManageIssueSheet(issue: issue),
    );
    if (message != null && mounted) {
      showAppSnackBar(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppLogo(markSize: 34), toolbarHeight: 64),
      body: IndexedStack(
        index: _currentTab.index,
        children: [
          DashboardScreen(
            onOpenResidents: () => _selectTab(ShellTab.residents),
            onOpenPayments: () => _selectTab(ShellTab.payments),
            onOpenIssues: () => _selectTab(ShellTab.issues),
          ),
          const ResidentsScreen(),
          const PaymentsScreen(),
          const IssuesScreen(),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab.index,
        onDestinationSelected: (index) => _selectTab(ShellTab.values[index]),
        destinations: [
          for (final tab in ShellTab.values)
            NavigationDestination(
              label: tab.label,
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
            ),
        ],
      ),
    );
  }
}
