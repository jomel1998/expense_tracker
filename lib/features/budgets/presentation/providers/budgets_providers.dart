import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_application_2/features/budgets/domain/budget.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

final budgetsRepositoryProvider =
    Provider<OfflineSyncRepository<Budget>>((ref) {
  return OfflineSyncRepository<Budget>(
    local: SyncedLocalTable<Budget>(
      database: ref.watch(appDatabaseProvider),
      tableName: 'budgets',
      toMap: (b) => b.toMap(),
      fromMap: Budget.fromMap,
      orderBy: 'updated_at DESC',
    ),
    remote: SyncedRemoteTable<Budget>(
      client: ref.watch(supabaseClientProvider),
      tableName: 'budgets',
      toRemoteMap: (b, userId) => b.toRemoteMap(userId),
      fromRemoteMap: Budget.fromRemoteMap,
    ),
  );
});

class BudgetsNotifier extends AsyncNotifier<List<Budget>> {
  @override
  Future<List<Budget>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];
    final repo = ref.watch(budgetsRepositoryProvider);
    final cached = await repo.getCached(userId);
    _syncInBackground(userId);
    return cached;
  }

  Future<void> _syncInBackground(String userId) async {
    final repo = ref.read(budgetsRepositoryProvider);
    final fresh = await repo.sync(userId);
    if (ref.read(currentUserIdProvider) == userId) {
      state = AsyncData(fresh);
    }
  }

  Future<void> add(Budget budget) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(budgetsRepositoryProvider);
    await repo.add(budget, userId);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }

  Future<void> edit(Budget budget) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(budgetsRepositoryProvider);
    await repo.update(budget, userId);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }

  Future<void> delete(String id) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(budgetsRepositoryProvider);
    await repo.remove(id);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }
}

final budgetsNotifierProvider =
    AsyncNotifierProvider<BudgetsNotifier, List<Budget>>(BudgetsNotifier.new);

final budgetsListProvider = Provider<List<Budget>>((ref) {
  return ref.watch(budgetsNotifierProvider).valueOrNull ?? const [];
});

enum BudgetStatus { ok, warning, exceeded }

/// A budget paired with its spend this period and derived progress/status.
class BudgetProgress {
  const BudgetProgress({required this.budget, required this.spent});

  final Budget budget;
  final double spent;

  double get limit => budget.amount;
  double get remaining => limit - spent;
  double get fraction => limit <= 0 ? 0 : (spent / limit);

  BudgetStatus get status {
    if (fraction >= 1.0) return BudgetStatus.exceeded;
    if (fraction >= 0.8) return BudgetStatus.warning;
    return BudgetStatus.ok;
  }
}

bool _inCurrentPeriod(DateTime date, BudgetPeriod period) {
  final now = DateTime.now();
  if (period == BudgetPeriod.monthly) {
    return date.year == now.year && date.month == now.month;
  }
  // Weekly: Monday → Sunday containing today.
  final startOfWeek = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: now.weekday - 1));
  final endOfWeek = startOfWeek.add(const Duration(days: 7));
  return !date.isBefore(startOfWeek) && date.isBefore(endOfWeek);
}

/// Budgets with their current-period spend computed from expense transactions.
final budgetProgressProvider = Provider<List<BudgetProgress>>((ref) {
  final budgets = ref.watch(budgetsListProvider);
  final txns = ref.watch(transactionsNotifierProvider).valueOrNull ?? const [];

  double spendFor(Budget b) {
    return txns
        .where((t) => t.type == TransactionType.expense)
        .where((t) => b.isOverall || t.categoryId == b.categoryId)
        .where((Transaction t) => _inCurrentPeriod(t.date, b.period))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  return budgets
      .map((b) => BudgetProgress(budget: b, spent: spendFor(b)))
      .toList();
});

/// Any budget at/over 80% — used to surface in-app alerts.
final budgetAlertsProvider = Provider<List<BudgetProgress>>((ref) {
  return ref
      .watch(budgetProgressProvider)
      .where((p) => p.status != BudgetStatus.ok)
      .toList();
});
