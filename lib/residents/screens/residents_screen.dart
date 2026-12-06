import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/core/widgets/page_header.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/models/resident.dart';
import 'package:stavia_admin/residents/riverpod/resident_state.dart';
import 'package:stavia_admin/residents/screens/resident_detail_screen.dart';

class ResidentsScreen extends ConsumerStatefulWidget {
  const ResidentsScreen({super.key});

  @override
  ConsumerState<ResidentsScreen> createState() => _ResidentsScreenState();
}

class _ResidentsScreenState extends ConsumerState<ResidentsScreen> {
  static const _searchDelay = Duration(milliseconds: 400);
  static const _statusFilters = [
    FilterOption('', 'All'),
    FilterOption('pending', 'Pending'),
    FilterOption('active', 'Active'),
    FilterOption('vacated', 'Vacated'),
  ];

  final _searchController = TextEditingController();
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (ref.read(residentProvider) is ResidentInitial) {
        ref.read(residentProvider.notifier).fetchResidents();
      }
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(
      _searchDelay,
      () => ref
          .read(residentProvider.notifier)
          .fetchResidents(search: value.trim()),
    );
  }

  Future<void> _openResident(Resident resident) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResidentDetailScreen(residentId: resident.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final residentState = ref.watch(residentProvider);
    final counts = residentState.counts;
    final isFirstLoad =
        residentState is ResidentInitial ||
        (residentState is ResidentStateLoading &&
            residentState.residents.isEmpty);

    return RefreshIndicator(
      color: AppColors.forest800,
      onRefresh: () => ref.read(residentProvider.notifier).fetchResidents(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PageHeader(
            title: 'Residents',
            subtitle:
                '${counts.active} active · ${counts.pending} pending · ${counts.unpaid} with dues',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Search name, phone, email or code',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          FilterChips(
            options: _statusFilters,
            selected: residentState.status,
            onSelected: (status) => ref
                .read(residentProvider.notifier)
                .fetchResidents(status: status),
          ),
          const SizedBox(height: 12),
          if (isFirstLoad)
            const LoadingView()
          else if (residentState is ResidentNotAvailable &&
              residentState.residents.isEmpty)
            ErrorView(
              message: residentState.errorMessage,
              onRetry: () =>
                  ref.read(residentProvider.notifier).fetchResidents(),
            )
          else if (residentState.residents.isEmpty)
            const EmptyState(text: 'No residents match.')
          else ...[
            for (final resident in residentState.residents) ...[
              _ResidentCard(
                resident: resident,
                onTap: () => _openResident(resident),
              ),
              const SizedBox(height: 10),
            ],
            if (residentState.hasMore)
              LoadMoreButton(
                isLoading: residentState is ResidentStateLoading,
                onPressed: () => ref.read(residentProvider.notifier).loadMore(),
              ),
          ],
        ],
      ),
    );
  }
}

class _ResidentCard extends StatelessWidget {
  const _ResidentCard({required this.resident, required this.onTap});

  final Resident resident;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.forest100,
              foregroundColor: AppColors.forest800,
              child: Text(
                resident.name.isEmpty ? '?' : resident.name[0].toUpperCase(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resident.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${resident.code} · ${resident.accommodation}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.zinc500,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: resident.status.label,
              tone: BadgeTone.residentStatus(resident.status.value),
            ),
          ],
        ),
      ),
    );
  }
}
