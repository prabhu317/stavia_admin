import 'package:stavia_admin/core/models/json_helpers.dart';

class AdminUser {
  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.initials,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
    id: toInt(json['id']),
    name: toText(json['name']),
    email: toText(json['email']),
    initials: toText(json['initials']),
  );

  final int id;
  final String name;
  final String email;
  final String initials;
}
