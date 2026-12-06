import 'package:stavia_admin/core/models/json_helpers.dart';

class BedOptions {
  const BedOptions({required this.floors, required this.tariffs});

  factory BedOptions.fromJson(Map<String, dynamic> json) => BedOptions(
    floors: toMapList(json['floors']).map(FloorOption.fromJson).toList(),
    tariffs: toMapList(json['tariffs']).map(TariffOption.fromJson).toList(),
  );

  final List<FloorOption> floors;
  final List<TariffOption> tariffs;
}

class FloorOption {
  const FloorOption({
    required this.floor,
    required this.label,
    required this.rooms,
  });

  factory FloorOption.fromJson(Map<String, dynamic> json) => FloorOption(
    floor: toInt(json['floor']),
    label: toText(json['label']),
    rooms: toMapList(json['rooms']).map(RoomOption.fromJson).toList(),
  );

  final int floor;
  final String label;
  final List<RoomOption> rooms;
}

class RoomOption {
  const RoomOption({
    required this.id,
    required this.name,
    required this.tariffId,
    required this.beds,
  });

  factory RoomOption.fromJson(Map<String, dynamic> json) => RoomOption(
    id: toInt(json['id']),
    name: toText(json['name']),
    tariffId: json['tariff_id'] == null ? null : toInt(json['tariff_id']),
    beds: toMapList(json['beds']).map(BedOption.fromJson).toList(),
  );

  final int id;
  final String name;
  final int? tariffId;
  final List<BedOption> beds;
}

class BedOption {
  const BedOption({required this.id, required this.label});

  factory BedOption.fromJson(Map<String, dynamic> json) =>
      BedOption(id: toInt(json['id']), label: toText(json['label']));

  final int id;
  final String label;
}

class TariffOption {
  const TariffOption({
    required this.id,
    required this.name,
    required this.monthlyRent,
  });

  factory TariffOption.fromJson(Map<String, dynamic> json) => TariffOption(
    id: toInt(json['id']),
    name: toText(json['name']),
    monthlyRent: toDouble(json['monthly_rent']),
  );

  final int id;
  final String name;
  final double monthlyRent;
}
