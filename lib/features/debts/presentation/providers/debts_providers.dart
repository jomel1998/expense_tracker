import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/core/providers/synced_list_notifier.dart';
import 'package:flutter_application_2/features/debts/domain/debt.dart';

final debtsRepositoryProvider = Provider<OfflineSyncRepository<Debt>>((ref) {
  return OfflineSyncRepository<Debt>(
    local: SyncedLocalTable<Debt>(
      database: ref.watch(appDatabaseProvider),
      tableName: 'debts',
      toMap: (d) => d.toMap(),
      fromMap: Debt.fromMap,
      orderBy: 'updated_at DESC',
    ),
    remote: SyncedRemoteTable<Debt>(
      client: ref.watch(supabaseClientProvider),
      tableName: 'debts',
      toRemoteMap: (d, userId) => d.toRemoteMap(userId),
      fromRemoteMap: Debt.fromRemoteMap,
    ),
  );
});

class DebtsNotifier extends SyncedListNotifier<Debt> {
  @override
  OfflineSyncRepository<Debt> get repository => ref.read(debtsRepositoryProvider);

  /// Record a repayment, reducing the outstanding balance (never below 0).
  Future<void> recordPayment(Debt debt, double amount) async {
    final newOutstanding = (debt.outstanding - amount).clamp(0.0, debt.principal);
    await edit(debt.copyWith(
      outstanding: newOutstanding,
      updatedAt: DateTime.now(),
    ));
  }
}

final debtsNotifierProvider =
    AsyncNotifierProvider<DebtsNotifier, List<Debt>>(DebtsNotifier.new);

final debtsListProvider = Provider<List<Debt>>((ref) {
  return ref.watch(debtsNotifierProvider).valueOrNull ?? const [];
});

/// Total still owed by the user.
final totalIOweProvider = Provider<double>((ref) {
  return ref
      .watch(debtsListProvider)
      .where((d) => d.direction == DebtDirection.iOwe && !d.isSettled)
      .fold(0.0, (sum, d) => sum + d.outstanding);
});

/// Total still owed to the user.
final totalOwedToMeProvider = Provider<double>((ref) {
  return ref
      .watch(debtsListProvider)
      .where((d) => d.direction == DebtDirection.owedToMe && !d.isSettled)
      .fold(0.0, (sum, d) => sum + d.outstanding);
});
