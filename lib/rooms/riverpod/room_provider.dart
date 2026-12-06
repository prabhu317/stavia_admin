import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/action_result.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/models/room.dart';
import 'package:stavia_admin/rooms/riverpod/room_state.dart';

typedef RoomResult = ({bool isSuccess, String message, Room? room});

class RoomProvider extends StateNotifier<RoomState> {
  RoomProvider() : super(const RoomInitial());

  Future<bool> fetchRooms({String? status}) async {
    final filter = status ?? state.status;
    try {
      state = RoomStateLoading(
        successMessage: '',
        errorMessage: '',
        rooms: state.rooms,
        tariffs: state.tariffs,
        stats: state.stats,
        status: filter,
      );
      final uri = Uri.parse('${Api.adminUrl}/rooms')
          .replace(queryParameters: {if (filter.isNotEmpty) 'status': filter});
      final responses = await Future.wait([
        DioServices.getApi(url: '$uri'),
        DioServices.getApi(url: '${Api.adminUrl}/tariffs'),
      ]);
      final roomResponse = responses[0];
      final tariffResponse = responses[1];
      if (!DioServices.isSuccess(roomResponse.$1)) {
        _fail(DioServices.errorMessage(roomResponse.$2), filter);
        return false;
      }
      if (!DioServices.isSuccess(tariffResponse.$1)) {
        _fail(DioServices.errorMessage(tariffResponse.$2), filter);
        return false;
      }
      state = RoomAvailable(
        successMessage: '',
        errorMessage: '',
        rooms: toMapList(roomResponse.$2['data']).map(Room.fromJson).toList(),
        tariffs: toMapList(tariffResponse.$2['data'])
            .map(Tariff.fromJson)
            .toList(),
        stats: RoomStats.fromJson(roomResponse.$2['stats']),
        status: filter,
      );
      return true;
    } catch (e) {
      log('fetchRooms error: $e');
      _fail('$e', filter);
      return false;
    }
  }

  void _fail(String message, String status) => state = RoomNotAvailable(
    successMessage: '',
    errorMessage: message,
    rooms: state.rooms,
    tariffs: state.tariffs,
    stats: state.stats,
    status: status,
  );

  Future<RoomResult> fetchRoom(int roomId) async {
    try {
      final response = await DioServices.getApi(
        url: '${Api.adminUrl}/rooms/$roomId',
      );
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
          room: null,
        );
      }
      return (
        isSuccess: true,
        message: '',
        room: Room.fromJson(response.$2['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      log('fetchRoom error: $e');
      return (isSuccess: false, message: '$e', room: null);
    }
  }

  Future<ActionResult> saveRoom({
    required int? roomId,
    required String number,
    required int floor,
    required String type,
    required int capacity,
    required int? tariffId,
  }) async {
    final body = {
      'number': number.trim(),
      'floor': floor,
      'type': type,
      'capacity': capacity,
      'tariff_id': tariffId,
    };
    return _run(
      roomId == null
          ? DioServices.postJsonApi(url: '${Api.adminUrl}/rooms', body: body)
          : DioServices.putJsonApi(
              url: '${Api.adminUrl}/rooms/$roomId',
              body: body,
            ),
      roomId == null ? 'Room ${number.trim()} added.' : 'Room updated.',
    );
  }

  Future<ActionResult> deleteRoom(int roomId) => _run(
    DioServices.deleteJsonApi(url: '${Api.adminUrl}/rooms/$roomId'),
    'Room deleted.',
  );

  Future<ActionResult> addTariff({
    required String name,
    required int? sharing,
    required String amount,
  }) => _run(
    DioServices.postJsonApi(
      url: '${Api.adminUrl}/tariffs',
      body: {'name': name.trim(), 'sharing': sharing, 'amount': amount.trim()},
    ),
    'Tariff added.',
  );

  Future<ActionResult> deleteTariff(int tariffId) => _run(
    DioServices.deleteJsonApi(url: '${Api.adminUrl}/tariffs/$tariffId'),
    'Tariff deleted.',
  );

  Future<ActionResult> _run(
    Future<(int, Map<String, dynamic>)> request,
    String successMessage,
  ) async {
    try {
      final response = await request;
      if (!DioServices.isSuccess(response.$1)) {
        return (
          isSuccess: false,
          message: DioServices.errorMessage(response.$2),
        );
      }
      await fetchRooms();
      return (isSuccess: true, message: successMessage);
    } catch (e) {
      log('room action error: $e');
      return (isSuccess: false, message: '$e');
    }
  }
}
