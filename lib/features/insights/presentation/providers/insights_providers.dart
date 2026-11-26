import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/core/utils/date_grouping.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

final _txnsProvider = Provider<List<Transaction>>((ref) {
  return ref.watch(transactionsNotifierProvider).valueOrNull ?? const [];
});

/// This-month vs last-month expense totals.
class MonthComparison {
  const MonthComparison({required this.thisMonth, required this.lastMonth});
  final double thisMonth;
  final double lastMonth;

  double get delta => thisMonth - lastMonth;
  double get percentChange =>
      lastMonth == 0 ? 0 : (delta / lastMonth) * 100;
}

final monthComparisonProvider = Provider<MonthComparison>((ref) {
  final txns = ref.watch(_txnsProvider);
  final now = DateTime.now();
  final thisStart = DateGrouping.monthStart(now);
  final lastStart = DateGrouping.monthStart(now, monthsAgo: 1);

  double sumBetween(DateTime start, DateTime end) => txns
      .where((t) => t.type == TransactionType.expense)
      .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
      .fold(0.0, (s, t) => s + t.amount);

  return MonthComparison(
    thisMonth: sumBetween(thisStart, DateTime(now.year, now.month + 1, 1)),
    lastMonth: sumBetween(lastStart, thisStart),
  );
});

/// A point on the spending trend line.
class MonthlyPoint {
  const MonthlyPoint({required this.label, required this.total});
  final String label;
  final double total;
}

/// Expense totals for the last 6 months (oldest → newest), zero-filled.
final monthlyTrendProvider = Provider<List<MonthlyPoint>>((ref) {
  final txns = ref.watch(_txnsProvider);
  final now = DateTime.now();
  final points = <MonthlyPoint>[];

  for (var i = 5; i >= 0; i--) {
    final start = DateGrouping.monthStart(now, monthsAgo: i);
    final end = DateTime(start.year, start.month + 1, 1);
    final total = txns
        .where((t) => t.type == TransactionType.expense)
        .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
        .fold(0.0, (s, t) => s + t.amount);
    points.add(MonthlyPoint(label: DateGrouping.monthShort(start), total: total));
  }
  return points;
});

/// Category → total expense for the current month (descending).
class CategorySlice {
  const CategorySlice({required this.category, required this.total});
  final AppCategory category;
  final double total;
}

final categoryBreakdownProvider = Provider<List<CategorySlice>>((ref) {
  final txns = ref.watch(_txnsProvider);
  final now = DateTime.now();
  final totals = <String, double>{};

  for (final t in txns.where((t) =>
      t.type == TransactionType.expense &&
      DateGrouping.isSameMonth(t.date, now))) {
    totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
  }

  final slices = totals.entries
      .map((e) => CategorySlice(
            category: AppCategories.byId(e.key),
            total: e.value,
          ))
      .toList()
    ..sort((a, b) => b.total.compareTo(a.total));
  return slices;
});
