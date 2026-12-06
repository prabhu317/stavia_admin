import 'package:stavia_admin/core/models/json_helpers.dart';

class SentAlert {
  const SentAlert({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    required this.recipientName,
  });

  factory SentAlert.fromJson(Map<String, dynamic> json) {
    final recipient = json['recipient'] is Map<String, dynamic>
        ? json['recipient'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return SentAlert(
      id: toInt(json['id']),
      title: toText(json['title']),
      body: toText(json['body']),
      isRead: json['is_read'] == true,
      createdAt: toDate(json['created_at']),
      recipientName: toText(recipient['name']),
    );
  }

  final int id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;
  final String recipientName;
}

class AlertRecipient {
  const AlertRecipient({required this.id, required this.name});

  final int id;
  final String name;
}
