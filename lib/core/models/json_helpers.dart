double toDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse('${value ?? ''}') ?? 0;
}

int toInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse('${value ?? ''}') ?? 0;
}

String toText(dynamic value) => value == null ? '' : '$value';

DateTime? toDate(dynamic value) {
  if (value == null) {
    return null;
  }
  return DateTime.tryParse('$value')?.toLocal();
}

List<Map<String, dynamic>> toMapList(dynamic value) {
  if (value is! List) {
    return [];
  }
  return value.whereType<Map<String, dynamic>>().toList();
}

class ValueLabel {
  const ValueLabel({required this.value, required this.label});

  factory ValueLabel.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return ValueLabel(
        value: toText(json['value']),
        label: toText(json['label']),
      );
    }
    return const ValueLabel(value: '', label: '');
  }

  final String value;
  final String label;
}

class PageMeta {
  const PageMeta({required this.currentPage, required this.lastPage});

  factory PageMeta.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return PageMeta(
        currentPage: toInt(json['current_page']),
        lastPage: toInt(json['last_page']),
      );
    }
    return const PageMeta(currentPage: 1, lastPage: 1);
  }

  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;
}
