import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/core/widgets/confirm_dialog.dart';
import 'package:stavia_admin/core/widgets/info_row.dart';
import 'package:stavia_admin/models/room.dart';
import 'package:stavia_admin/rooms/riverpod/room_state.dart';

class RoomDetailSheet extends ConsumerStatefulWidget {
  const RoomDetailSheet({
    required this.roomId,
    required this.onEdit,
    super.key,
  });

  final int roomId;
  final ValueChanged<Room> onEdit;

  @override
  ConsumerState<RoomDetailSheet> createState() => _RoomDetailSheetState();
}

class _RoomDetailSheetState extends ConsumerState<RoomDetailSheet> {
  Room? _room;
  String _errorMessage = '';
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorMessage = '');
    final result = await ref
        .read(roomProvider.notifier)
        .fetchRoom(widget.roomId);
    if (!mounted) {
      return;
    }
    setState(() {
      _room = result.room;
      _errorMessage = result.message;
    });
  }

  void _edit(Room room) {
    Navigator.of(context).pop();
    widget.onEdit(room);
  }

  Future<void> _delete(Room room) async {
    final isConfirmed = await confirmAction(
      context,
      title: 'Delete ${room.name}?',
      message: 'The room and its ${room.bedsCount} bed(s) will be removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!isConfirmed) {
      return;
    }
    setState(() => _isDeleting = true);
    final result = await ref.read(roomProvider.notifier).deleteRoom(room.id);
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result.message);
      return;
    }
    setState(() => _isDeleting = false);
    showAppSnackBar(context, result.message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final room = _room;
    if (room == null) {
      return SizedBox(
        height: 240,
        child: _errorMessage.isEmpty
            ? const LoadingView()
            : ErrorView(message: _errorMessage, onRetry: _load),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(room.name, style: AppTheme.serif(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              '${room.floorLabel} · ${room.type.label}',
              style: const TextStyle(color: AppColors.zinc500),
            ),
            const SizedBox(height: 12),
            InfoRow(
              label: 'Tariff',
              value: room.tariff == null
                  ? 'None'
                  : '${room.tariff!.name} · ${Formatters.money(room.tariff!.monthlyRent)}',
            ),
            InfoRow(
              label: 'Beds',
              value: '${room.occupiedBedsCount} of ${room.bedsCount} occupied',
            ),
            const SizedBox(height: 12),
            for (final bed in room.beds)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  bed.isOccupied ? Icons.bed : Icons.bed_outlined,
                  color: bed.isOccupied
                      ? AppColors.forest700
                      : AppColors.zinc500,
                ),
                title: Text(bed.label),
                trailing: Text(
                  bed.isOccupied ? bed.residentName : 'Free',
                  style: TextStyle(
                    color: bed.isOccupied
                        ? AppColors.zinc900
                        : AppColors.zinc500,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isDeleting || room.occupiedBedsCount > 0
                        ? null
                        : () => _delete(room),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _edit(room),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
            if (room.occupiedBedsCount > 0) ...[
              const SizedBox(height: 8),
              const Text(
                'Move the residents out before deleting this room.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: AppColors.zinc500),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
