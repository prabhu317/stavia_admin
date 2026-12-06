import 'package:stavia_admin/core/models/json_helpers.dart';

class ElectricityShare {
  const ElectricityShare({
    required this.id,
    required this.amount,
    required this.residentName,
    required this.roomName,
    required this.billingMonthLabel,
    required this.isBilled,
    required this.isPaid,
    required this.paidAt,
  });

  factory ElectricityShare.fromJson(Map<String, dynamic> json) {
    final resident = json['resident'] is Map<String, dynamic>
        ? json['resident'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final bill = json['bill'] is Map<String, dynamic>
        ? json['bill'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return ElectricityShare(
      id: toInt(json['id']),
      amount: toDouble(json['amount']),
      residentName: toText(resident['name']),
      roomName: toText(bill['room']),
      billingMonthLabel: toText(bill['billing_month_label']),
      isBilled: json['payment_id'] != null,
      isPaid: json['is_paid'] == true,
      paidAt: toDate(json['paid_at']),
    );
  }

  final int id;
  final double amount;
  final String residentName;
  final String roomName;
  final String billingMonthLabel;
  final bool isBilled;
  final bool isPaid;
  final DateTime? paidAt;
}

class ElectricityBill {
  const ElectricityBill({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.billingMonth,
    required this.billingMonthLabel,
    required this.amount,
    required this.status,
    required this.sharesCount,
    required this.paidSharesCount,
    required this.shares,
  });

  factory ElectricityBill.fromJson(Map<String, dynamic> json) {
    final room = json['room'] is Map<String, dynamic>
        ? json['room'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final shares = toMapList(json['shares'])
        .map(ElectricityShare.fromJson)
        .toList();
    return ElectricityBill(
      id: toInt(json['id']),
      roomId: toInt(room['id']),
      roomName: toText(room['name']),
      billingMonth: toText(json['billing_month']),
      billingMonthLabel: toText(json['billing_month_label']),
      amount: toDouble(json['amount']),
      status: ValueLabel.fromJson(json['status']),
      sharesCount: json['shares_count'] == null
          ? shares.length
          : toInt(json['shares_count']),
      paidSharesCount: json['paid_shares_count'] == null
          ? shares.where((share) => share.isPaid).length
          : toInt(json['paid_shares_count']),
      shares: shares,
    );
  }

  final int id;
  final int roomId;
  final String roomName;
  final String billingMonth;
  final String billingMonthLabel;
  final double amount;
  final ValueLabel status;
  final int sharesCount;
  final int paidSharesCount;
  final List<ElectricityShare> shares;

  bool get isDraft => status.value == 'draft';

  DateTime get month {
    final parts = billingMonth.split('-');
    if (parts.length != 2) {
      return DateTime.now();
    }
    return DateTime(toInt(parts[0]), toInt(parts[1]));
  }
}

class ElectricityStats {
  const ElectricityStats({
    this.bills = 0,
    this.drafts = 0,
    this.unpaidShares = 0,
    this.total = 0,
    this.paid = 0,
    this.unpaid = 0,
  });

  factory ElectricityStats.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ElectricityStats();
    }
    return ElectricityStats(
      bills: toInt(json['bills']),
      drafts: toInt(json['drafts']),
      unpaidShares: toInt(json['unpaidShares']),
      total: toDouble(json['total']),
      paid: toDouble(json['paid']),
      unpaid: toDouble(json['unpaid']),
    );
  }

  final int bills;
  final int drafts;
  final int unpaidShares;
  final double total;
  final double paid;
  final double unpaid;
}
