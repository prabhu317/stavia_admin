import 'package:stavia_admin/core/models/json_helpers.dart';

class Resident {
  const Resident({
    required this.id,
    required this.code,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.onboardingCompleted,
    required this.dateOfBirth,
    required this.emergencyContactPrimary,
    required this.emergencyContactSecondary,
    required this.foodPreference,
    required this.joiningDate,
    required this.vacatingDate,
    required this.advanceAmount,
    required this.roomName,
    required this.bedLabel,
    required this.tariffName,
    required this.monthlyRent,
    required this.bedId,
    required this.tariffId,
    required this.photoUrl,
    required this.documents,
  });

  factory Resident.fromJson(Map<String, dynamic> json) {
    final room = json['room'];
    final tariff = json['tariff'];
    return Resident(
      id: toInt(json['id']),
      code: toText(json['code']),
      name: toText(json['name']),
      email: toText(json['email']),
      phone: toText(json['phone']),
      status: ValueLabel.fromJson(json['status']),
      onboardingCompleted: json['onboarding_completed'] == true,
      dateOfBirth: toDate(json['date_of_birth']),
      emergencyContactPrimary: toText(json['emergency_contact_primary']),
      emergencyContactSecondary: toText(json['emergency_contact_secondary']),
      foodPreference: ValueLabel.fromJson(json['food_preference']),
      joiningDate: toDate(json['joining_date']),
      vacatingDate: toDate(json['vacating_date']),
      advanceAmount: toDouble(json['advance_amount']),
      roomName: room is Map<String, dynamic> ? toText(room['name']) : '',
      bedLabel: room is Map<String, dynamic> ? toText(room['bed']) : '',
      tariffName: tariff is Map<String, dynamic> ? toText(tariff['name']) : '',
      monthlyRent: tariff is Map<String, dynamic>
          ? toDouble(tariff['monthly_rent'])
          : 0,
      bedId: json['bed_id'] == null ? null : toInt(json['bed_id']),
      tariffId: json['tariff_id'] == null ? null : toInt(json['tariff_id']),
      photoUrl: toText(json['photo_url']),
      documents: toMapList(json['documents'])
          .map(ResidentDocument.fromJson)
          .toList(),
    );
  }

  final int id;
  final String code;
  final String name;
  final String email;
  final String phone;
  final ValueLabel status;
  final bool onboardingCompleted;
  final DateTime? dateOfBirth;
  final String emergencyContactPrimary;
  final String emergencyContactSecondary;
  final ValueLabel foodPreference;
  final DateTime? joiningDate;
  final DateTime? vacatingDate;
  final double advanceAmount;
  final String roomName;
  final String bedLabel;
  final String tariffName;
  final double monthlyRent;
  final int? bedId;
  final int? tariffId;
  final String photoUrl;
  final List<ResidentDocument> documents;

  bool get isPending => status.value == 'pending';

  bool get isActive => status.value == 'active';

  bool get isVacated => status.value == 'vacated';

  String get accommodation =>
      roomName.isEmpty ? 'No bed assigned' : '$roomName / $bedLabel';
}

class ResidentDocument {
  const ResidentDocument({
    required this.id,
    required this.name,
    required this.url,
  });

  factory ResidentDocument.fromJson(Map<String, dynamic> json) =>
      ResidentDocument(
        id: toInt(json['id']),
        name: toText(json['name']),
        url: toText(json['url']),
      );

  final int id;
  final String name;
  final String url;
}

class ResidentCounts {
  const ResidentCounts({
    this.total = 0,
    this.active = 0,
    this.unpaid = 0,
    this.pending = 0,
  });

  factory ResidentCounts.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ResidentCounts();
    }
    return ResidentCounts(
      total: toInt(json['total']),
      active: toInt(json['active']),
      unpaid: toInt(json['unpaid']),
      pending: toInt(json['pending']),
    );
  }

  final int total;
  final int active;
  final int unpaid;
  final int pending;
}
