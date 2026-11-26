import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/constants/payment_methods.dart';
import 'package:flutter_application_2/core/utils/date_grouping.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

/// Selected payment-method filter (null = All).
final paymentMethodFilterProvider = StateProvider<PaymentMethod?>((ref) => null);

/// Free-text search query.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Flat list after applying the payment-method filter and search query.
final filteredTransactionsProvider = Provider<List<Transaction>>((ref) {
  final all = ref.watch(transactionsNotifierProvider).valueOrNull ?? const [];
  final method = ref.watch(paymentMethodFilterProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return all.where((t) {
    if (method != null && t.paymentMethod != method) return false;
    if (query.isNotEmpty) {
      final inTitle = t.title.toLowerCase().contains(query);
      final inNote = (t.note ?? '').toLowerCase().contains(query);
      if (!inTitle && !inNote) return false;
    }
    return true;
  }).toList();
});

/// A date bucket (e.g. "Today") with its transactions.
class TransactionGroup {
  const TransactionGroup(this.label, this.items);
  final String label;
  final List<Transaction> items;

  double get total =>
      items.fold(0, (sum, t) => sum + t.signedAmount);
}

/// Filtered transactions grouped into Today / Yesterday / date buckets,
/// preserving the newest-first order.
final groupedTransactionsProvider = Provider<List<TransactionGroup>>((ref) {
  final items = ref.watch(filteredTransactionsProvider);
  final groups = <String, List<Transaction>>{};
  final order = <String>[];

  for (final t in items) {
    final label = DateGrouping.bucketLabel(t.date);
    if (!groups.containsKey(label)) {
      groups[label] = [];
      order.add(label);
    }
    groups[label]!.add(t);
  }

  return [for (final label in order) TransactionGroup(label, groups[label]!)];
});
