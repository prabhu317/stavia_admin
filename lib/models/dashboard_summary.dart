import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/models/payment.dart';
import 'package:stavia_admin/models/resident.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.activeResidents,
    required this.beds,
    required this.freeBeds,
    required this.openIssues,
    required this.collectedThisMonth,
    required this.outstandingThisMonth,
    required this.pendingResidents,
    required this.vacatingSoon,
    required this.vacancies,
    required this.recentIssues,
    required this.overduePayments,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return DashboardSummary(
      activeResidents: toInt(stats['active_residents']),
      beds: toInt(stats['beds']),
      freeBeds: toInt(stats['free_beds']),
      openIssues: toInt(stats['open_issues']),
      collectedThisMonth: toDouble(stats['collected_this_month']),
      outstandingThisMonth: toDouble(stats['outstanding_this_month']),
      pendingResidents: toMapList(json['pending_residents'])
          .map(Resident.fromJson)
          .toList(),
      vacatingSoon: toMapList(json['vacating_soon'])
          .map(Resident.fromJson)
          .toList(),
      vacancies: toMapList(json['vacancies']).map(Vacancy.fromJson).toList(),
      recentIssues: toMapList(json['recent_issues'])
          .map(IssueSummary.fromJson)
          .toList(),
      overduePayments: toMapList(json['overdue_payments'])
          .map(Payment.fromJson)
          .toList(),
    );
  }

  final int activeResidents;
  final int beds;
  final int freeBeds;
  final int openIssues;
  final double collectedThisMonth;
  final double outstandingThisMonth;
  final List<Resident> pendingResidents;
  final List<Resident> vacatingSoon;
  final List<Vacancy> vacancies;
  final List<IssueSummary> recentIssues;
  final List<Payment> overduePayments;
}

class Vacancy {
  const Vacancy({
    required this.bedId,
    required this.room,
    required this.bed,
    required this.monthlyRent,
    required this.freeFrom,
    required this.currentResident,
  });

  factory Vacancy.fromJson(Map<String, dynamic> json) => Vacancy(
    bedId: toInt(json['bed_id']),
    room: toText(json['room']),
    bed: toText(json['bed']),
    monthlyRent: json['monthly_rent'] == null
        ? null
        : toDouble(json['monthly_rent']),
    freeFrom: toDate(json['free_from']),
    currentResident: toText(json['current_resident']),
  );

  final int bedId;
  final String room;
  final String bed;
  final double? monthlyRent;
  final DateTime? freeFrom;
  final String currentResident;
}

class IssueSummary {
  const IssueSummary({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    required this.resident,
  });

  factory IssueSummary.fromJson(Map<String, dynamic> json) => IssueSummary(
    id: toInt(json['id']),
    title: toText(json['title']),
    status: ValueLabel.fromJson(json['status']),
    priority: ValueLabel.fromJson(json['priority']),
    resident: toText(json['resident']),
  );

  final int id;
  final String title;
  final ValueLabel status;
  final ValueLabel priority;
  final String resident;
}
