import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/app_card.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/empty_state.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/core/widgets/stat_card.dart';
import 'package:stavia_admin/core/widgets/status_badge.dart';
import 'package:stavia_admin/models/room.dart';
import 'package:stavia_admin/rooms/riverpod/room_state.dart';
import 'package:stavia_admin/rooms/screens/room_detail_sheet.dart';
import 'package:stavia_admin/rooms/screens/room_form_sheet.dart';
import 'package:stavia_admin/rooms/screens/tariffs_screen.dart';

class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key});

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  static const _statusFilters = [
    FilterOption('', 'All'),
    FilterOption('available', 'With free beds'),
    FilterOption('full', 'Full'),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(roomProvider.notifier).fetchRooms());
  }

  Future<void> _openForm([Room? room]) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RoomFormSheet(room: room),
    );
    if (message != null && mounted) {
      showAppSnackBar(context, message);
    }
  }

  Future<void> _openRoom(Room room) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RoomDetailSheet(roomId: room.id, onEdit: _openForm),
    );
    if (message != null && mounted) {
      showAppSnackBar(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final stats = roomState.stats;
    final isFirstLoad =
        roomState is RoomInitial ||
        (roomState is RoomStateLoading && roomState.rooms.isEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rooms'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TariffsScreen()),
            ),
            icon: const Icon(Icons.sell_outlined),
            label: const Text('Tariffs'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add room'),
      ),
      body: RefreshIndicator(
        color: AppColors.forest800,
        onRefresh: () => ref.read(roomProvider.notifier).fetchRooms(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            StatGrid(
              children: [
                StatCard(
                  label: 'Rooms',
                  value: '${stats.total}',
                  hint: '${stats.full} full · ${stats.available} with space',
                  icon: Icons.meeting_room_outlined,
                ),
                StatCard(
                  label: 'Free beds',
                  value: '${stats.freeBeds} / ${stats.beds}',
                  icon: Icons.bed_outlined,
                  tone: StatTone.sky,
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilterChips(
              options: _statusFilters,
              selected: roomState.status,
              onSelected: (status) =>
                  ref.read(roomProvider.notifier).fetchRooms(status: status),
            ),
            const SizedBox(height: 12),
            if (isFirstLoad)
              const LoadingView()
            else if (roomState is RoomNotAvailable && roomState.rooms.isEmpty)
              ErrorView(
                message: roomState.errorMessage,
                onRetry: () => ref.read(roomProvider.notifier).fetchRooms(),
              )
            else if (roomState.rooms.isEmpty)
              const EmptyState(text: 'No rooms here yet.')
            else
              for (final room in roomState.rooms) ...[
                _RoomCard(room: room, onTap: () => _openRoom(room)),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.onTap});

  final Room room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tariff = room.tariff;
    final occupancy = room.bedsCount == 0
        ? 0.0
        : room.occupiedBedsCount / room.bedsCount;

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
                    room.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusBadge(
                  label: room.type.label,
                  tone: BadgeTone.roomType(room.type.value),
                ),
                const SizedBox(width: 6),
                StatusBadge(
                  label: room.isFull ? 'Full' : '${room.freeBeds} free',
                  tone: BadgeTone.named(room.isFull ? 'zinc' : 'green'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                room.floorLabel,
                if (tariff != null)
                  '${tariff.name} · ${Formatters.money(tariff.monthlyRent)}',
              ].join(' · '),
              style: const TextStyle(fontSize: 12.5, color: AppColors.zinc500),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: occupancy,
                      minHeight: 6,
                      color: AppColors.forest700,
                      backgroundColor: AppColors.zinc100,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${room.occupiedBedsCount}/${room.bedsCount} beds',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.zinc600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
