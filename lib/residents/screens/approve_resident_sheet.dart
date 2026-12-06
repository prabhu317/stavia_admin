import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/async_views.dart';
import 'package:stavia_admin/models/bed_options.dart';
import 'package:stavia_admin/models/resident.dart';
import 'package:stavia_admin/residents/riverpod/resident_state.dart';

class ApproveResidentSheet extends ConsumerStatefulWidget {
  const ApproveResidentSheet({required this.resident, super.key});

  final Resident resident;

  @override
  ConsumerState<ApproveResidentSheet> createState() =>
      _ApproveResidentSheetState();
}

class _ApproveResidentSheetState extends ConsumerState<ApproveResidentSheet> {
  final _advanceController = TextEditingController(text: '0');
  BedOptions? _options;
  String _errorMessage = '';
  bool _isSaving = false;
  FloorOption? _floor;
  RoomOption? _room;
  BedOption? _bed;
  int? _tariffId;
  DateTime _joiningDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _advanceController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    final options = await ref.read(residentProvider.notifier).fetchBedOptions();
    if (!mounted) {
      return;
    }
    setState(() {
      _options = options;
      _errorMessage = options == null
          ? 'Could not load the free beds. Please try again.'
          : '';
    });
  }

  void _selectFloor(FloorOption? floor) => setState(() {
    _floor = floor;
    _room = null;
    _bed = null;
  });

  void _selectRoom(RoomOption? room) => setState(() {
    _room = room;
    _bed = null;
    _tariffId = room?.tariffId ?? _tariffId;
  });

  Future<void> _pickJoiningDate() async {
    final picked = await showDatePicker(
      context: context,
      helpText: 'Joining date',
      initialDate: _joiningDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _joiningDate = picked);
    }
  }

  Future<void> _submit() async {
    final bed = _bed;
    final tariffId = _tariffId;
    if (bed == null || tariffId == null) {
      setState(() => _errorMessage = 'Please choose a bed and a tariff.');
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = '';
    });
    final result = await ref
        .read(residentProvider.notifier)
        .approve(
          residentId: widget.resident.id,
          bedId: bed.id,
          tariffId: tariffId,
          joiningDate: Formatters.apiDate(_joiningDate),
          advanceAmount: _advanceController.text,
        );
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result.resident);
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final floorsWithFreeBeds =
        options?.floors
            .where((floor) => floor.rooms.any((room) => room.beds.isNotEmpty))
            .toList() ??
        const <FloorOption>[];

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
            Text(
              'Approve ${widget.resident.name}',
              style: AppTheme.serif(fontSize: 20),
            ),
            const SizedBox(height: 16),
            FormErrorText(_errorMessage),
            if (options == null && _errorMessage.isEmpty)
              const LoadingView()
            else if (options != null) ...[
              DropdownButtonFormField<FloorOption>(
                initialValue: _floor,
                decoration: const InputDecoration(labelText: 'Floor'),
                items: [
                  for (final floor in floorsWithFreeBeds)
                    DropdownMenuItem(value: floor, child: Text(floor.label)),
                ],
                onChanged: _selectFloor,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<RoomOption>(
                key: ValueKey('room-${_floor?.floor}'),
                initialValue: _room,
                decoration: const InputDecoration(labelText: 'Room'),
                items: [
                  for (final room in _floor?.rooms ?? const <RoomOption>[])
                    if (room.beds.isNotEmpty)
                      DropdownMenuItem(
                        value: room,
                        child: Text('${room.name} (${room.beds.length} free)'),
                      ),
                ],
                onChanged: _selectRoom,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<BedOption>(
                key: ValueKey('bed-${_room?.id}'),
                initialValue: _bed,
                decoration: const InputDecoration(labelText: 'Bed'),
                items: [
                  for (final bed in _room?.beds ?? const <BedOption>[])
                    DropdownMenuItem(value: bed, child: Text(bed.label)),
                ],
                onChanged: (bed) => setState(() => _bed = bed),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                key: ValueKey('tariff-$_tariffId'),
                initialValue: _tariffId,
                decoration: const InputDecoration(labelText: 'Tariff'),
                items: [
                  for (final tariff in options.tariffs)
                    DropdownMenuItem(
                      value: tariff.id,
                      child: Text(
                        '${tariff.name} · ${Formatters.money(tariff.monthlyRent)}',
                      ),
                    ),
                ],
                onChanged: (tariffId) => setState(() => _tariffId = tariffId),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickJoiningDate,
                icon: const Icon(Icons.event),
                label: Text('Joining ${Formatters.date(_joiningDate)}'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _advanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Advance (₹)'),
              ),
              const SizedBox(height: 20),
              LoadingButton(
                label: 'Approve',
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
