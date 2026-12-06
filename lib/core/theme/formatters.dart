import 'package:intl/intl.dart';

class Formatters {
  static final _wholeRupees = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  static final _rupeesWithPaise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String money(double amount) {
    final rounded = (amount * 100).round() / 100;
    return rounded % 1 == 0
        ? _wholeRupees.format(rounded)
        : _rupeesWithPaise.format(rounded);
  }

  static String date(DateTime? value, [String pattern = 'd MMM y']) =>
      value == null ? '—' : DateFormat(pattern).format(value);

  static String dateTime(DateTime? value) =>
      value == null ? '—' : DateFormat('d MMM y, h:mm a').format(value);

  static String apiDate(DateTime value) =>
      DateFormat('yyyy-MM-dd').format(value);

  static String timeAgo(DateTime? value) {
    if (value == null) {
      return '';
    }
    final difference = DateTime.now().difference(value);
    if (difference.inSeconds < 60) {
      return 'just now';
    }
    if (difference.inMinutes < 60) {
      return _plural(difference.inMinutes, 'minute');
    }
    if (difference.inHours < 24) {
      return _plural(difference.inHours, 'hour');
    }
    if (difference.inDays < 7) {
      return _plural(difference.inDays, 'day');
    }
    if (difference.inDays < 30) {
      return _plural(difference.inDays ~/ 7, 'week');
    }
    if (difference.inDays < 365) {
      return _plural(difference.inDays ~/ 30, 'month');
    }
    return _plural(difference.inDays ~/ 365, 'year');
  }

  static String _plural(int count, String unit) =>
      '$count $unit${count == 1 ? '' : 's'} ago';
}
