import 'package:stavia_admin/core/models/json_helpers.dart';

class Issue {
  const Issue({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.adminResponse,
    required this.createdAt,
    required this.residentName,
    required this.accommodation,
  });

  factory Issue.fromJson(Map<String, dynamic> json) {
    final resident = json['resident'] is Map<String, dynamic>
        ? json['resident'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return Issue(
      id: toInt(json['id']),
      title: toText(json['title']),
      description: toText(json['description']),
      category: ValueLabel.fromJson(json['category']),
      priority: ValueLabel.fromJson(json['priority']),
      status: ValueLabel.fromJson(json['status']),
      adminResponse: toText(json['admin_response']),
      createdAt: toDate(json['created_at']),
      residentName: toText(resident['name']),
      accommodation: toText(resident['accommodation']),
    );
  }

  final int id;
  final String title;
  final String description;
  final ValueLabel category;
  final ValueLabel priority;
  final ValueLabel status;
  final String adminResponse;
  final DateTime? createdAt;
  final String residentName;
  final String accommodation;
}

class IssueCounts {
  const IssueCounts({
    this.open = 0,
    this.inProgress = 0,
    this.resolved = 0,
    this.urgent = 0,
  });

  factory IssueCounts.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const IssueCounts();
    }
    return IssueCounts(
      open: toInt(json['open']),
      inProgress: toInt(json['in_progress']),
      resolved: toInt(json['resolved']),
      urgent: toInt(json['urgent']),
    );
  }

  final int open;
  final int inProgress;
  final int resolved;
  final int urgent;
}
