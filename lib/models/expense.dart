import 'package:stavia_admin/core/models/json_helpers.dart';

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.spentOn,
    required this.notes,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: toInt(json['id']),
    title: toText(json['title']),
    category: ValueLabel.fromJson(json['category']),
    amount: toDouble(json['amount']),
    spentOn: toDate(json['spent_on']),
    notes: toText(json['notes']),
  );

  final int id;
  final String title;
  final ValueLabel category;
  final double amount;
  final DateTime? spentOn;
  final String notes;
}

class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.total,
    required this.percent,
  });

  factory CategoryTotal.fromJson(Map<String, dynamic> json) => CategoryTotal(
    category: ValueLabel.fromJson(json['category']),
    total: toDouble(json['total']),
    percent: toDouble(json['percent']),
  );

  final ValueLabel category;
  final double total;
  final double percent;
}

class MonthTotal {
  const MonthTotal({required this.month, required this.total});

  factory MonthTotal.fromJson(Map<String, dynamic> json) => MonthTotal(
    month: DateTime.tryParse('${toText(json['month'])}-01') ?? DateTime.now(),
    total: toDouble(json['total']),
  );

  final DateTime month;
  final double total;
}

class ProfitAndLoss {
  const ProfitAndLoss({
    this.period = 'this_month',
    this.rent = 0,
    this.electricity = 0,
    this.income = 0,
    this.expenses = 0,
    this.net = 0,
    this.margin,
  });

  factory ProfitAndLoss.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ProfitAndLoss();
    }
    return ProfitAndLoss(
      period: toText(json['period']),
      rent: toDouble(json['rent']),
      electricity: toDouble(json['electricity']),
      income: toDouble(json['income']),
      expenses: toDouble(json['expenses']),
      net: toDouble(json['net']),
      margin: json['margin'] == null ? null : toDouble(json['margin']),
    );
  }

  final String period;
  final double rent;
  final double electricity;
  final double income;
  final double expenses;
  final double net;
  final double? margin;
}

class ExpenseReport {
  const ExpenseReport({
    this.thisMonth = 0,
    this.lastMonth = 0,
    this.changePercent,
    this.lastSevenDays = 0,
    this.dailyAverage = 0,
    this.topCategoryLabel = '',
    this.topCategoryAmount = 0,
    this.profitAndLoss = const ProfitAndLoss(),
    this.categoryBreakdown = const [],
    this.monthlyComparison = const [],
  });

  factory ExpenseReport.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return ExpenseReport(
      thisMonth: toDouble(stats['this_month']),
      lastMonth: toDouble(stats['last_month']),
      changePercent: stats['change_percent'] == null
          ? null
          : toDouble(stats['change_percent']),
      lastSevenDays: toDouble(stats['last_seven_days']),
      dailyAverage: toDouble(stats['daily_average']),
      topCategoryLabel: ValueLabel.fromJson(stats['top_category']).label,
      topCategoryAmount: toDouble(stats['top_category_amount']),
      profitAndLoss: ProfitAndLoss.fromJson(json['profit_and_loss']),
      categoryBreakdown: toMapList(json['category_breakdown'])
          .map(CategoryTotal.fromJson)
          .toList(),
      monthlyComparison: toMapList(json['monthly_comparison'])
          .map(MonthTotal.fromJson)
          .toList(),
    );
  }

  final double thisMonth;
  final double lastMonth;
  final double? changePercent;
  final double lastSevenDays;
  final double dailyAverage;
  final String topCategoryLabel;
  final double topCategoryAmount;
  final ProfitAndLoss profitAndLoss;
  final List<CategoryTotal> categoryBreakdown;
  final List<MonthTotal> monthlyComparison;
}
