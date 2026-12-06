import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/alerts/riverpod/alert_state.dart';
import 'package:stavia_admin/alerts/screens/send_alert_sheet.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/models/sent_alert.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(alertProvider.notifier).fetchAlerts());
  }

  Future<void> _send() async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SendAlertSheet(),
    );
    if (message != null && mounted) {
      showAppSnackBar(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertState = ref.watch(alertProvider);
    final isFirstLoad =
        alertState is AlertInitial ||
        (alertState is AlertStateLoading && alertState.alerts.isEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _send,
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('Send alert'),
      ),
      body: RefreshIndicator(
        color: AppColors.forest800,
        onRefresh: () => ref.read(alertProvider.notifier).fetchAlerts(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (isFirstLoad)
              const LoadingView()
            else if (alertState is AlertNotAvailable &&
                alertState.alerts.isEmpty)
              ErrorView(
                message: alertState.errorMessage,
                onRetry: () => ref.read(alertProvider.notifier).fetchAlerts(),
              )
            else if (alertState.alerts.isEmpty)
              const EmptyState(text: 'No alerts sent yet.')
            else ...[
              for (final alert in alertState.alerts) ...[
                _AlertCard(alert: alert),
                const SizedBox(height: 10),
              ],
              if (alertState.hasMore)
                LoadMoreButton(
                  isLoading: alertState is AlertStateLoading,
                  onPressed: () => ref.read(alertProvider.notifier).loadMore(),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final SentAlert alert;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  alert.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              StatusBadge(
                label: alert.isRead ? 'Read' : 'Unread',
                tone: BadgeTone.named(alert.isRead ? 'green' : 'zinc'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${alert.recipientName} · ${Formatters.timeAgo(alert.createdAt)}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.zinc500),
          ),
          const SizedBox(height: 8),
          Text(alert.body, style: const TextStyle(color: AppColors.zinc700)),
        ],
      ),
    );
  }
}
