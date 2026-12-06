import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/core/widgets/page_header.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/issues/riverpod/issue_state.dart';
import 'package:stavia_admin/issues/screens/manage_issue_sheet.dart';
import 'package:stavia_admin/models/issue.dart';

class IssuesScreen extends ConsumerStatefulWidget {
  const IssuesScreen({super.key});

  @override
  ConsumerState<IssuesScreen> createState() => _IssuesScreenState();
}

class _IssuesScreenState extends ConsumerState<IssuesScreen> {
  static const _statusFilters = [
    FilterOption('', 'All'),
    FilterOption('open', 'Open'),
    FilterOption('in_progress', 'In progress'),
    FilterOption('resolved', 'Resolved'),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (ref.read(issueProvider) is IssueInitial) {
        ref.read(issueProvider.notifier).fetchIssues();
      }
    });
  }

  Future<void> _manage(Issue issue) async {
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
    final issueState = ref.watch(issueProvider);
    final counts = issueState.counts;
    final isFirstLoad =
        issueState is IssueInitial ||
        (issueState is IssueStateLoading && issueState.issues.isEmpty);

    return RefreshIndicator(
      color: AppColors.forest800,
      onRefresh: () => ref.read(issueProvider.notifier).fetchIssues(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PageHeader(
            title: 'Issues',
            subtitle:
                '${counts.open} open · ${counts.inProgress} in progress · ${counts.urgent} urgent',
          ),
          const SizedBox(height: 16),
          FilterChips(
            options: _statusFilters,
            selected: issueState.status,
            onSelected: (status) =>
                ref.read(issueProvider.notifier).fetchIssues(status: status),
          ),
          const SizedBox(height: 12),
          if (isFirstLoad)
            const LoadingView()
          else if (issueState is IssueNotAvailable && issueState.issues.isEmpty)
            ErrorView(
              message: issueState.errorMessage,
              onRetry: () => ref.read(issueProvider.notifier).fetchIssues(),
            )
          else if (issueState.issues.isEmpty)
            const EmptyState(text: 'No issues here.')
          else ...[
            for (final issue in issueState.issues) ...[
              _IssueCard(issue: issue, onTap: () => _manage(issue)),
              const SizedBox(height: 10),
            ],
            if (issueState.hasMore)
              LoadMoreButton(
                isLoading: issueState is IssueStateLoading,
                onPressed: () => ref.read(issueProvider.notifier).loadMore(),
              ),
          ],
        ],
      ),
    );
  }
}

class _IssueCard extends StatelessWidget {
  const _IssueCard({required this.issue, required this.onTap});

  final Issue issue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    issue.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusBadge(
                  label: issue.status.label,
                  tone: BadgeTone.issueStatus(issue.status.value),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                issue.residentName,
                if (issue.accommodation.isNotEmpty) issue.accommodation,
                Formatters.timeAgo(issue.createdAt),
              ].join(' · '),
              style: const TextStyle(fontSize: 12.5, color: AppColors.zinc500),
            ),
            const SizedBox(height: 8),
            Text(
              issue.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.zinc700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                StatusBadge(
                  label: issue.priority.label,
                  tone: BadgeTone.issuePriority(issue.priority.value),
                ),
                StatusBadge(
                  label: issue.category.label,
                  tone: BadgeTone.named('zinc'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
