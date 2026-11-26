import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

enum ReportPeriod {
  today('Today'),
  week('This Week'),
  month('This Month'),
  year('This Year');

  const ReportPeriod(this.label);
  final String label;
}

final reportPeriodProvider =
    StateProvider<ReportPeriod>((ref) => ReportPeriod.month);

class CategoryTotal {
  const CategoryTotal({required this.category, required this.total});
  final AppCategory category;
  final double total;
}

class Report {
  const Report({
    required this.period,
    required this.transactions,
    required this.income,
    required this.expense,
    required this.topCategories,
  });

  final ReportPeriod period;
  final List<Transaction> transactions;
  final double income;
  final double expense;
  final List<CategoryTotal> topCategories;

  double get net => income - expense;
}

DateTime _startOf(ReportPeriod period, DateTime now) {
  switch (period) {
    case ReportPeriod.today:
      return DateTime(now.year, now.month, now.day);
    case ReportPeriod.week:
      final monday = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      return monday;
    case ReportPeriod.month:
      return DateTime(now.year, now.month, 1);
    case ReportPeriod.year:
      return DateTime(now.year, 1, 1);
  }
}

final currentReportProvider = Provider<Report>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final all = ref.watch(transactionsNotifierProvider).valueOrNull ?? const [];
  final now = DateTime.now();
  final start = _startOf(period, now);

  final inRange = all
      .where((t) => !t.date.isBefore(start) && !t.date.isAfter(now))
      .toList();

  double income = 0;
  double expense = 0;
  final byCategory = <String, double>{};
  for (final t in inRange) {
    if (t.type == TransactionType.income) {
      income += t.amount;
    } else if (t.type == TransactionType.expense) {
      expense += t.amount;
      byCategory[t.categoryId] = (byCategory[t.categoryId] ?? 0) + t.amount;
    }
  }

  final top = byCategory.entries
      .map((e) =>
          CategoryTotal(category: AppCategories.byId(e.key), total: e.value))
      .toList()
    ..sort((a, b) => b.total.compareTo(a.total));

  return Report(
    period: period,
    transactions: inRange,
    income: income,
    expense: expense,
    topCategories: top,
  );
});
