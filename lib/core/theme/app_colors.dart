import 'package:flutter/material.dart';

class AppColors {
  static const forest50 = Color(0xFFF1F6F4);
  static const forest100 = Color(0xFFDCE9E4);
  static const forest200 = Color(0xFFBBD3CA);
  static const forest500 = Color(0xFF467667);
  static const forest700 = Color(0xFF2D4C43);
  static const forest800 = Color(0xFF233D36);
  static const forest900 = Color(0xFF1D332D);

  static const gold50 = Color(0xFFFBF7EC);
  static const gold100 = Color(0xFFF5ECD0);
  static const gold200 = Color(0xFFECD9A3);
  static const gold300 = Color(0xFFE0C174);
  static const gold400 = Color(0xFFD6AE57);
  static const gold500 = Color(0xFFC99A3E);
  static const gold700 = Color(0xFF8A5E2A);

  static const cream = Color(0xFFF8F4EE);

  static const zinc50 = Color(0xFFFAFAFA);
  static const zinc100 = Color(0xFFF4F4F5);
  static const zinc200 = Color(0xFFE4E4E7);
  static const zinc300 = Color(0xFFD4D4D8);
  static const zinc500 = Color(0xFF71717A);
  static const zinc600 = Color(0xFF52525B);
  static const zinc700 = Color(0xFF3F3F46);
  static const zinc900 = Color(0xFF18181B);

  static const red100 = Color(0xFFFEE2E2);
  static const red600 = Color(0xFFDC2626);
  static const amber100 = Color(0xFFFEF3C7);
  static const amber600 = Color(0xFFD97706);
  static const sky100 = Color(0xFFE0F2FE);
  static const sky600 = Color(0xFF0284C7);
}

class BadgeTone {
  const BadgeTone(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static const _tones = {
    'green': BadgeTone(Color(0xFFDCFCE7), Color(0xFF15803D)),
    'red': BadgeTone(Color(0xFFFEE2E2), Color(0xFFB91C1C)),
    'amber': BadgeTone(Color(0xFFFEF3C7), Color(0xFFB45309)),
    'zinc': BadgeTone(Color(0xFFF4F4F5), Color(0xFF3F3F46)),
    'sky': BadgeTone(Color(0xFFE0F2FE), Color(0xFF0369A1)),
    'yellow': BadgeTone(Color(0xFFFEF9C3), Color(0xFFA16207)),
    'teal': BadgeTone(Color(0xFFCCFBF1), Color(0xFF0F766E)),
    'orange': BadgeTone(Color(0xFFFFEDD5), Color(0xFFC2410C)),
    'indigo': BadgeTone(Color(0xFFE0E7FF), Color(0xFF4338CA)),
    'lime': BadgeTone(Color(0xFFECFCCB), Color(0xFF4D7C0F)),
  };

  static BadgeTone named(String name) => _tones[name] ?? _tones['zinc']!;

  static const _paymentStatus = {
    'paid': 'green',
    'due': 'amber',
    'overdue': 'red',
  };
  static const _issueStatus = {
    'open': 'red',
    'in_progress': 'amber',
    'resolved': 'green',
  };
  static const _issuePriority = {
    'low': 'zinc',
    'medium': 'amber',
    'high': 'red',
  };
  static const _residentStatus = {
    'pending': 'amber',
    'active': 'green',
    'vacated': 'zinc',
  };

  static const _electricityStatus = {'draft': 'amber', 'finalized': 'green'};
  static const _expenseCategory = {
    'groceries': 'lime',
    'canteen': 'orange',
    'maintenance': 'sky',
    'utilities': 'yellow',
    'salaries': 'indigo',
    'housekeeping': 'teal',
  };
  static const _roomType = {'ac': 'sky', 'non_ac': 'amber'};

  static BadgeTone electricityStatus(String value) =>
      named(_electricityStatus[value] ?? 'zinc');

  static BadgeTone expenseCategory(String value) =>
      named(_expenseCategory[value] ?? 'zinc');

  static BadgeTone roomType(String value) => named(_roomType[value] ?? 'zinc');

  static BadgeTone paymentStatus(String value) =>
      named(_paymentStatus[value] ?? 'zinc');

  static BadgeTone issueStatus(String value) =>
      named(_issueStatus[value] ?? 'zinc');

  static BadgeTone issuePriority(String value) =>
      named(_issuePriority[value] ?? 'zinc');

  static BadgeTone residentStatus(String value) =>
      named(_residentStatus[value] ?? 'zinc');
}

enum StatTone {
  forest(AppColors.forest100, AppColors.forest700),
  gold(AppColors.gold100, AppColors.gold700),
  red(AppColors.red100, AppColors.red600),
  amber(AppColors.amber100, AppColors.amber600),
  sky(AppColors.sky100, AppColors.sky600);

  const StatTone(this.background, this.foreground);

  final Color background;
  final Color foreground;
}
