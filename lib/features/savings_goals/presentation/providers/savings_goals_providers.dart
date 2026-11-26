import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/core/providers/synced_list_notifier.dart';
import 'package:flutter_application_2/features/savings_goals/domain/savings_goal.dart';

final savingsGoalsRepositoryProvider =
    Provider<OfflineSyncRepository<SavingsGoal>>((ref) {
  return OfflineSyncRepository<SavingsGoal>(
    local: SyncedLocalTable<SavingsGoal>(
      database: ref.watch(appDatabaseProvider),
      tableName: 'savings_goals',
      toMap: (g) => g.toMap(),
      fromMap: SavingsGoal.fromMap,
      orderBy: 'updated_at DESC',
    ),
    remote: SyncedRemoteTable<SavingsGoal>(
      client: ref.watch(supabaseClientProvider),
      tableName: 'savings_goals',
      toRemoteMap: (g, userId) => g.toRemoteMap(userId),
      fromRemoteMap: SavingsGoal.fromRemoteMap,
    ),
  );
});

class SavingsGoalsNotifier extends SyncedListNotifier<SavingsGoal> {
  @override
  OfflineSyncRepository<SavingsGoal> get repository =>
      ref.read(savingsGoalsRepositoryProvider);

  /// Add funds towards a goal.
  Future<void> addFunds(SavingsGoal goal, double amount) async {
    await edit(goal.copyWith(
      savedAmount: goal.savedAmount + amount,
      updatedAt: DateTime.now(),
    ));
  }
}

final savingsGoalsNotifierProvider =
    AsyncNotifierProvider<SavingsGoalsNotifier, List<SavingsGoal>>(
  SavingsGoalsNotifier.new,
);

final savingsGoalsListProvider = Provider<List<SavingsGoal>>((ref) {
  return ref.watch(savingsGoalsNotifierProvider).valueOrNull ?? const [];
});

final totalSavedProvider = Provider<double>((ref) {
  return ref
      .watch(savingsGoalsListProvider)
      .fold(0.0, (sum, g) => sum + g.savedAmount);
});
