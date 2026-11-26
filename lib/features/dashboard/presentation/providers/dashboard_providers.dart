import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/core/utils/date_grouping.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

/// All transactions (empty while loading / signed out).
final _allTransactionsProvider = Provider<List<Transaction>>((ref) {
  return ref.watch(transactionsNotifierProvider).valueOrNull ?? const [];
});

double _sumFor(
  List<Transaction> txns, {
  required TransactionType type,
  required bool thisMonth,
}) {
  final now = DateTime.now();
  return txns
      .where((t) => t.type == type)
      .where((t) => !thisMonth || DateGrouping.isSameMonth(t.date, now))
      .fold(0.0, (sum, t) => sum + t.amount);
}

final monthlyIncomeProvider = Provider<double>((ref) {
  return _sumFor(ref.watch(_allTransactionsProvider),
      type: TransactionType.income, thisMonth: true);
});

final monthlyExpenseProvider = Provider<double>((ref) {
  return _sumFor(ref.watch(_allTransactionsProvider),
      type: TransactionType.expense, thisMonth: true);
});

/// Net of income minus expense across all time (available balance proxy).
final netBalanceProvider = Provider<double>((ref) {
  final txns = ref.watch(_allTransactionsProvider);
  final income =
      _sumFor(txns, type: TransactionType.income, thisMonth: false);
  final expense =
      _sumFor(txns, type: TransactionType.expense, thisMonth: false);
  return income - expense;
});

final todaySpendProvider = Provider<double>((ref) {
  final now = DateTime.now();
  return ref
      .watch(_allTransactionsProvider)
      .where((t) => t.isExpenseType && DateGrouping.isSameDay(t.date, now))
      .fold(0.0, (sum, t) => sum + t.amount);
});

final recentTransactionsProvider = Provider<List<Transaction>>((ref) {
  final txns = ref.watch(_allTransactionsProvider);
  return txns.take(5).toList();
});

extension on Transaction {
  bool get isExpenseType => type == TransactionType.expense;
}
