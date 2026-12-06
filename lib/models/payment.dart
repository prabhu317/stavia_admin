import 'package:stavia_admin/core/models/json_helpers.dart';

class Payment {
  const Payment({
    required this.id,
    required this.billingPeriodLabel,
    required this.dueDate,
    required this.rentAmount,
    required this.variableFee,
    required this.electricityAmount,
    required this.total,
    required this.paidAmount,
    required this.remaining,
    required this.status,
    required this.paidAt,
    required this.method,
    required this.notes,
    required this.residentId,
    required this.residentCode,
    required this.residentName,
    required this.accommodation,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    final resident = json['resident'] is Map<String, dynamic>
        ? json['resident'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return Payment(
      id: toInt(json['id']),
      billingPeriodLabel: toText(json['billing_period_label']),
      dueDate: toDate(json['due_date']),
      rentAmount: toDouble(json['rent_amount']),
      variableFee: toDouble(json['variable_fee']),
      electricityAmount: toDouble(json['electricity_amount']),
      total: toDouble(json['total']),
      paidAmount: toDouble(json['paid_amount']),
      remaining: toDouble(json['remaining']),
      status: ValueLabel.fromJson(json['status']),
      paidAt: toDate(json['paid_at']),
      method: toText(json['method']),
      notes: toText(json['notes']),
      residentId: toInt(resident['id']),
      residentCode: toText(resident['code']),
      residentName: toText(resident['name']),
      accommodation: toText(resident['accommodation']),
    );
  }

  final int id;
  final String billingPeriodLabel;
  final DateTime? dueDate;
  final double rentAmount;
  final double variableFee;
  final double electricityAmount;
  final double total;
  final double paidAmount;
  final double remaining;
  final ValueLabel status;
  final DateTime? paidAt;
  final String method;
  final String notes;
  final int residentId;
  final String residentCode;
  final String residentName;
  final String accommodation;

  bool get hasRemaining => remaining > 0;

  bool get hasPaidSomething => paidAmount > 0;
}

class PaymentTotals {
  const PaymentTotals({
    this.collected = 0,
    this.outstanding = 0,
    this.due = 0,
    this.overdue = 0,
  });

  factory PaymentTotals.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const PaymentTotals();
    }
    return PaymentTotals(
      collected: toDouble(json['collected']),
      outstanding: toDouble(json['outstanding']),
      due: toInt(json['due']),
      overdue: toInt(json['overdue']),
    );
  }

  final double collected;
  final double outstanding;
  final int due;
  final int overdue;
}
