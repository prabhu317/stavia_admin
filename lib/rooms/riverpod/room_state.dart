import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/models/room.dart';
import 'package:stavia_admin/rooms/riverpod/room_provider.dart';

final roomProvider = StateNotifierProvider<RoomProvider, RoomState>((ref) {
  return RoomProvider();
});

class RoomState {
  const RoomState({
    required this.successMessage,
    required this.errorMessage,
    this.rooms = const [],
    this.tariffs = const [],
    this.stats = const RoomStats(),
    this.status = '',
  });

  final String successMessage;
  final String errorMessage;
  final List<Room> rooms;
  final List<Tariff> tariffs;
  final RoomStats stats;
  final String status;
}

class RoomInitial extends RoomState {
  const RoomInitial() : super(successMessage: '', errorMessage: '');
}

class RoomStateLoading extends RoomState {
  const RoomStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.rooms,
    super.tariffs,
    super.stats,
    super.status,
  });
}

class RoomAvailable extends RoomState {
  const RoomAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.rooms,
    super.tariffs,
    super.stats,
    super.status,
  });
}

class RoomNotAvailable extends RoomState {
  const RoomNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.rooms,
    super.tariffs,
    super.stats,
    super.status,
  });
}
