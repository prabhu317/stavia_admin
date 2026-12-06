import 'package:stavia_admin/core/models/json_helpers.dart';

class Tariff {
  const Tariff({
    required this.id,
    required this.name,
    required this.sharing,
    required this.monthlyRent,
    required this.residentsCount,
  });

  factory Tariff.fromJson(Map<String, dynamic> json) => Tariff(
    id: toInt(json['id']),
    name: toText(json['name']),
    sharing: json['sharing'] == null ? null : toInt(json['sharing']),
    monthlyRent: toDouble(json['monthly_rent']),
    residentsCount: toInt(json['residents_count']),
  );

  final int id;
  final String name;
  final int? sharing;
  final double monthlyRent;
  final int residentsCount;

  bool get isInUse => residentsCount > 0;
}

class RoomBed {
  const RoomBed({
    required this.id,
    required this.label,
    required this.residentId,
    required this.residentName,
  });

  factory RoomBed.fromJson(Map<String, dynamic> json) {
    final resident = json['resident'] is Map<String, dynamic>
        ? json['resident'] as Map<String, dynamic>
        : null;
    return RoomBed(
      id: toInt(json['id']),
      label: toText(json['label']),
      residentId: resident == null ? null : toInt(resident['id']),
      residentName: toText(resident?['name']),
    );
  }

  final int id;
  final String label;
  final int? residentId;
  final String residentName;

  bool get isOccupied => residentId != null;
}

class Room {
  const Room({
    required this.id,
    required this.number,
    required this.name,
    required this.floor,
    required this.floorLabel,
    required this.type,
    required this.capacity,
    required this.tariff,
    required this.bedsCount,
    required this.occupiedBedsCount,
    required this.beds,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    final beds = toMapList(json['beds']).map(RoomBed.fromJson).toList();
    return Room(
      id: toInt(json['id']),
      number: toText(json['number']),
      name: toText(json['name']),
      floor: toInt(json['floor']),
      floorLabel: toText(json['floor_label']),
      type: ValueLabel.fromJson(json['type']),
      capacity: toInt(json['capacity']),
      tariff: json['tariff'] is Map<String, dynamic>
          ? Tariff.fromJson(json['tariff'] as Map<String, dynamic>)
          : null,
      bedsCount: json['beds_count'] == null
          ? beds.length
          : toInt(json['beds_count']),
      occupiedBedsCount: json['occupied_beds_count'] == null
          ? beds.where((bed) => bed.isOccupied).length
          : toInt(json['occupied_beds_count']),
      beds: beds,
    );
  }

  final int id;
  final String number;
  final String name;
  final int floor;
  final String floorLabel;
  final ValueLabel type;
  final int capacity;
  final Tariff? tariff;
  final int bedsCount;
  final int occupiedBedsCount;
  final List<RoomBed> beds;

  int get freeBeds => bedsCount - occupiedBedsCount;

  bool get isFull => bedsCount > 0 && freeBeds <= 0;
}

class RoomStats {
  const RoomStats({
    this.total = 0,
    this.full = 0,
    this.available = 0,
    this.beds = 0,
    this.freeBeds = 0,
  });

  factory RoomStats.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const RoomStats();
    }
    return RoomStats(
      total: toInt(json['total']),
      full: toInt(json['full']),
      available: toInt(json['available']),
      beds: toInt(json['beds']),
      freeBeds: toInt(json['freeBeds']),
    );
  }

  final int total;
  final int full;
  final int available;
  final int beds;
  final int freeBeds;
}
