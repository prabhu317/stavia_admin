import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/auth/screens/auth_layout.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';
import 'package:stavia_admin/core/theme/formatters.dart';
import 'package:stavia_admin/core/widgets/filter_chips.dart';
import 'package:stavia_admin/models/room.dart';
import 'package:stavia_admin/rooms/riverpod/room_state.dart';

class RoomFormSheet extends ConsumerStatefulWidget {
  const RoomFormSheet({this.room, super.key});

  final Room? room;

  @override
  ConsumerState<RoomFormSheet> createState() => _RoomFormSheetState();
}

class _RoomFormSheetState extends ConsumerState<RoomFormSheet> {
  static const _types = [
    FilterOption('ac', 'AC'),
    FilterOption('non_ac', 'Non-AC'),
  ];
  static const _maxCapacity = 12;

  final _formKey = GlobalKey<FormState>();
  late final _numberController = TextEditingController(
    text: widget.room?.number ?? '',
  );
  late final _floorController = TextEditingController(
    text: widget.room == null ? '' : '${widget.room!.floor}',
  );
  late String _type = widget.room?.type.value ?? 'non_ac';
  late int _capacity = widget.room?.capacity ?? 2;
  late int? _tariffId = widget.room?.tariff?.id;
  String _errorMessage = '';
  bool _isSaving = false;

  bool get _isEditing => widget.room != null;

  int get _minCapacity {
    final occupied = widget.room?.occupiedBedsCount ?? 0;
    return occupied < 1 ? 1 : occupied;
  }

  @override
  void dispose() {
    _numberController.dispose();
    _floorController.dispose();
    super.dispose();
  }

  String? _validateFloor(String? value) {
    final floor = int.tryParse(value?.trim() ?? '');
    if (floor == null || floor < 0 || floor > 50) {
      return 'Enter a floor from 0 (ground) to 50.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = '';
    });
    final result = await ref
        .read(roomProvider.notifier)
        .saveRoom(
          roomId: widget.room?.id,
          number: _numberController.text,
          floor: int.parse(_floorController.text.trim()),
          type: _type,
          capacity: _capacity,
          tariffId: _tariffId,
        );
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result.message);
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tariffs = ref.watch(roomProvider).tariffs;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit ${widget.room!.name}' : 'Add room',
                style: AppTheme.serif(fontSize: 20),
              ),
              const SizedBox(height: 16),
              FormErrorText(_errorMessage),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _numberController,
                      decoration: const InputDecoration(
                        labelText: 'Room number',
                      ),
                      validator: (value) => Validators.filled(
                        value,
                        'Please enter the room number.',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _floorController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Floor',
                        hintText: '0 for ground',
                      ),
                      validator: _validateFloor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilterChips(
                options: _types,
                selected: _type,
                onSelected: (type) => setState(() => _type = type),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Beds',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: _capacity > _minCapacity
                        ? () => setState(() => _capacity--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '$_capacity',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: _capacity < _maxCapacity
                        ? () => setState(() => _capacity++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                initialValue: tariffs.any((tariff) => tariff.id == _tariffId)
                    ? _tariffId
                    : null,
                decoration: const InputDecoration(labelText: 'Tariff'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('None')),
                  for (final tariff in tariffs)
                    DropdownMenuItem(
                      value: tariff.id,
                      child: Text(
                        '${tariff.name} · ${Formatters.money(tariff.monthlyRent)}',
                      ),
                    ),
                ],
                onChanged: (tariffId) => setState(() => _tariffId = tariffId),
              ),
              const SizedBox(height: 20),
              LoadingButton(
                label: _isEditing ? 'Save' : 'Add room',
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
