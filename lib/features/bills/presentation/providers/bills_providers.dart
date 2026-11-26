import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_2/core/constants/payment_methods.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/core/providers/synced_list_notifier.dart';
import 'package:flutter_application_2/core/services/notification_service.dart';
import 'package:flutter_application_2/features/bills/domain/bill.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

final billsRepositoryProvider = Provider<OfflineSyncRepository<Bill>>((ref) {
  return OfflineSyncRepository<Bill>(
    local: SyncedLocalTable<Bill>(
      database: ref.watch(appDatabaseProvider),
      tableName: 'bills',
      toMap: (b) => b.toMap(),
      fromMap: Bill.fromMap,
      orderBy: 'due_date ASC',
    ),
    remote: SyncedRemoteTable<Bill>(
      client: ref.watch(supabaseClientProvider),
      tableName: 'bills',
      toRemoteMap: (b, userId) => b.toRemoteMap(userId),
      fromRemoteMap: Bill.fromRemoteMap,
    ),
  );
});

class BillsNotifier extends SyncedListNotifier<Bill> {
  @override
  OfflineSyncRepository<Bill> get repository => ref.read(billsRepositoryProvider);

  @override
  Future<void> onChanged(List<Bill> items) async {
    for (final b in items) {
      final id = NotificationService.idFrom('bill_${b.id}');
      if (b.isSettled) {
        await NotificationService.instance.cancel(id);
        continue;
      }
      await NotificationService.instance.schedule(
        id: id,
        title: '${b.name} is due',
        body: '${b.type.label} payment is due.',
        when: DateTime(b.dueDate.year, b.dueDate.month, b.dueDate.day, 9),
      );
    }
  }

  /// Mark a bill paid: record an expense transaction, then advance (recurring)
  /// or settle (one-off) the bill.
  Future<void> markPaid(Bill bill) async {
    await ref.read(transactionsNotifierProvider.notifier).add(
          Transaction(
            id: const Uuid().v4(),
            type: TransactionType.expense,
            title: bill.name,
            amount: bill.amount,
            date: DateTime.now(),
            categoryId: 'bills',
            paymentMethod: PaymentMethod.bank,
            note: 'Bill payment',
          ),
        );

    final next = DateTime(
        bill.dueDate.year, bill.dueDate.month + 1, bill.dueDate.day);
    await edit(bill.copyWith(
      dueDate: bill.isRecurring ? next : bill.dueDate,
      lastPaidDate: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
  }
}

final billsNotifierProvider =
    AsyncNotifierProvider<BillsNotifier, List<Bill>>(BillsNotifier.new);

final billsListProvider = Provider<List<Bill>>((ref) {
  return ref.watch(billsNotifierProvider).valueOrNull ?? const [];
});

final overdueBillsProvider = Provider<List<Bill>>((ref) {
  return ref
      .watch(billsListProvider)
      .where((b) => b.status == BillStatus.overdue)
      .toList();
});

/// Unsettled bills due within the next 7 days (overdue or due soon), soonest
/// first — used for dashboard surfacing.
final upcomingBillsProvider = Provider<List<Bill>>((ref) {
  final now = DateTime.now();
  final horizon = now.add(const Duration(days: 7));
  final list = ref
      .watch(billsListProvider)
      .where((b) => !b.isSettled && b.dueDate.isBefore(horizon))
      .toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return list;
});
