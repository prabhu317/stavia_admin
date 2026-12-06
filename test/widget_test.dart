import 'package:flutter_test/flutter_test.dart';
import 'package:stavia_admin/models/bed_options.dart';
import 'package:stavia_admin/models/dashboard_summary.dart';
import 'package:stavia_admin/models/electricity.dart';
import 'package:stavia_admin/models/expense.dart';
import 'package:stavia_admin/models/payment.dart';
import 'package:stavia_admin/models/resident.dart';
import 'package:stavia_admin/models/room.dart';

void main() {
  test('parses an admin resident with her bed, tariff and documents', () {
    final resident = Resident.fromJson({
      'id': 7,
      'code': 'STV-007',
      'name': 'Kavya Nair',
      'status': {'value': 'pending', 'label': 'Pending'},
      'onboarding_completed': true,
      'food_preference': {'value': 'veg', 'label': 'Veg'},
      'advance_amount': 5000,
      'room': {'name': 'Room 204', 'bed': 'B2'},
      'tariff': {'name': 'Two sharing', 'monthly_rent': 9500},
      'bed_id': 12,
      'tariff_id': null,
      'photo_url': 'https://example.test/photo',
      'documents': [
        {'id': 3, 'name': 'aadhaar.pdf', 'url': 'https://example.test/doc/3'},
      ],
    });

    expect(resident.isPending, isTrue);
    expect(resident.accommodation, 'Room 204 / B2');
    expect(resident.monthlyRent, 9500);
    expect(resident.bedId, 12);
    expect(resident.tariffId, isNull);
    expect(resident.documents.single.name, 'aadhaar.pdf');
  });

  test('describes a resident without a bed', () {
    final resident = Resident.fromJson({
      'id': 1,
      'status': {'value': 'vacated', 'label': 'Vacated'},
      'room': null,
    });

    expect(resident.isVacated, isTrue);
    expect(resident.accommodation, 'No bed assigned');
  });

  test(
    'parses a bill with the resident it belongs to and the month totals',
    () {
      final payment = Payment.fromJson({
        'id': 4,
        'billing_period_label': 'November 2026',
        'due_date': '2026-11-05',
        'total': 8500,
        'paid_amount': 0,
        'remaining': 8500,
        'status': {'value': 'overdue', 'label': 'Overdue'},
        'resident': {
          'id': 7,
          'code': 'STV-007',
          'name': 'Kavya Nair',
          'accommodation': 'Room 204 / B2',
        },
      });
      final totals = PaymentTotals.fromJson({
        'collected': 8500,
        'outstanding': 6000,
        'due': 0,
        'overdue': 1,
      });

      expect(payment.residentName, 'Kavya Nair');
      expect(payment.hasRemaining, isTrue);
      expect(payment.hasPaidSomething, isFalse);
      expect(totals.outstanding, 6000);
      expect(totals.overdue, 1);
    },
  );

  test('parses the dashboard stats and lists', () {
    final summary = DashboardSummary.fromJson({
      'stats': {
        'active_residents': 1,
        'beds': 2,
        'free_beds': 1,
        'open_issues': 1,
        'collected_this_month': 3000,
        'outstanding_this_month': 5000,
      },
      'pending_residents': [
        {
          'id': 9,
          'name': 'Asha Menon',
          'status': {'value': 'pending', 'label': 'Pending'},
        },
      ],
      'vacating_soon': [],
      'vacancies': [
        {
          'bed_id': 3,
          'bed': 'B1',
          'room': 'Room 101',
          'monthly_rent': null,
          'free_from': null,
          'current_resident': null,
        },
      ],
      'recent_issues': [],
      'overdue_payments': [],
    });

    expect(summary.freeBeds, 1);
    expect(summary.outstandingThisMonth, 5000);
    expect(summary.pendingResidents.single.name, 'Asha Menon');
    expect(summary.vacancies.single.monthlyRent, isNull);
    expect(summary.vacancies.single.freeFrom, isNull);
  });

  test('parses the floor, room and bed picker options', () {
    final options = BedOptions.fromJson({
      'floors': [
        {
          'floor': 0,
          'label': 'Ground floor',
          'rooms': [
            {
              'id': 1,
              'name': 'Room 001',
              'tariff_id': 2,
              'beds': [
                {'id': 5, 'label': 'B1'},
              ],
            },
          ],
        },
      ],
      'tariffs': [
        {'id': 2, 'name': 'Single', 'monthly_rent': 12000},
      ],
    });

    expect(options.floors.single.label, 'Ground floor');
    expect(options.floors.single.rooms.single.tariffId, 2);
    expect(options.floors.single.rooms.single.beds.single.label, 'B1');
    expect(options.tariffs.single.monthlyRent, 12000);
  });

  test('parses a room with its beds and works out free space', () {
    final room = Room.fromJson({
      'id': 2,
      'number': '101',
      'name': 'Room 101',
      'floor': 1,
      'floor_label': 'First floor',
      'type': {'value': 'ac', 'label': 'AC'},
      'capacity': 2,
      'tariff': {'id': 1, 'name': 'Two sharing', 'monthly_rent': 8000},
      'beds': [
        {
          'id': 3,
          'label': 'B1',
          'resident': {'id': 7, 'name': 'Ananya Rao'},
        },
        {'id': 4, 'label': 'B2', 'resident': null},
      ],
    });

    expect(room.bedsCount, 2);
    expect(room.occupiedBedsCount, 1);
    expect(room.freeBeds, 1);
    expect(room.isFull, isFalse);
    expect(room.tariff?.monthlyRent, 8000);
    expect(room.beds.first.residentName, 'Ananya Rao');
    expect(room.beds.last.isOccupied, isFalse);
  });

  test('parses a finalized electricity bill and its billing month', () {
    final bill = ElectricityBill.fromJson({
      'id': 5,
      'room': {'id': 2, 'name': 'Room 101', 'floor': 1},
      'billing_month': '2026-11',
      'billing_month_label': 'November 2026',
      'amount': 1200,
      'status': {'value': 'finalized', 'label': 'Finalized'},
      'shares': [
        {
          'id': 1,
          'amount': 600,
          'resident': {'id': 7, 'name': 'Ananya Rao'},
          'payment_id': 9,
          'is_paid': false,
          'paid_at': null,
        },
      ],
    });

    expect(bill.isDraft, isFalse);
    expect(bill.month, DateTime(2026, 11));
    expect(bill.sharesCount, 1);
    expect(bill.paidSharesCount, 0);
    expect(bill.shares.single.isBilled, isTrue);
  });

  test('parses the expense report with a loss and no previous month', () {
    final report = ExpenseReport.fromJson({
      'stats': {
        'this_month': 4500,
        'last_month': 0,
        'change_percent': null,
        'top_category': {'value': 'groceries', 'label': 'Groceries'},
      },
      'profit_and_loss': {
        'period': 'this_month',
        'income': 0,
        'expenses': 4500,
        'net': -4500,
        'margin': null,
      },
      'category_breakdown': [
        {
          'category': {'value': 'groceries', 'label': 'Groceries'},
          'total': 4500,
          'percent': 100,
        },
      ],
      'monthly_comparison': [
        {'month': '2026-12', 'total': 4500},
      ],
    });

    expect(report.changePercent, isNull);
    expect(report.topCategoryLabel, 'Groceries');
    expect(report.profitAndLoss.net, -4500);
    expect(report.profitAndLoss.margin, isNull);
    expect(report.categoryBreakdown.single.percent, 100);
    expect(report.monthlyComparison.single.month, DateTime(2026, 12));
  });
}
