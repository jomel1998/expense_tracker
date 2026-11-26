import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';

final transactionsRepositoryProvider =
    Provider<OfflineSyncRepository<Transaction>>((ref) {
  return OfflineSyncRepository<Transaction>(
    local: SyncedLocalTable<Transaction>(
      database: ref.watch(appDatabaseProvider),
      tableName: 'transactions',
      toMap: (t) => t.toMap(),
      fromMap: Transaction.fromMap,
      orderBy: 'date DESC',
    ),
    remote: SyncedRemoteTable<Transaction>(
      client: ref.watch(supabaseClientProvider),
      tableName: 'transactions',
      toRemoteMap: (t, userId) => t.toRemoteMap(userId),
      fromRemoteMap: Transaction.fromRemoteMap,
    ),
  );
});

/// True while a background push/pull sync is running (drives the spinner
/// without blanking the list).
final syncingProvider = StateProvider<bool>((ref) => false);

/// Source of truth for the transaction list. Loads the local cache
/// immediately, then syncs with Supabase in the background. Rebuilds when the
/// signed-in user changes (via [currentUserIdProvider]).
class TransactionsNotifier extends AsyncNotifier<List<Transaction>> {
  @override
  Future<List<Transaction>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];

    final repo = ref.watch(transactionsRepositoryProvider);
    final cached = await repo.getCached(userId);
    _syncInBackground(userId);
    return cached;
  }

  Future<void> _syncInBackground(String userId) async {
    final repo = ref.read(transactionsRepositoryProvider);
    ref.read(syncingProvider.notifier).state = true;
    try {
      final fresh = await repo.sync(userId);
      // Guard against a stale write if the user switched mid-sync.
      if (ref.read(currentUserIdProvider) == userId) {
        state = AsyncData(fresh);
      }
    } finally {
      ref.read(syncingProvider.notifier).state = false;
    }
  }

  Future<void> add(Transaction txn) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(transactionsRepositoryProvider);
    await repo.add(txn, userId);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }

  Future<void> edit(Transaction txn) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(transactionsRepositoryProvider);
    await repo.update(txn, userId);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }

  Future<void> delete(String id) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(transactionsRepositoryProvider);
    await repo.remove(id);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }

  /// Pull-to-refresh: just re-run push/pull.
  Future<void> refresh() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await _syncInBackground(userId);
  }
}

final transactionsNotifierProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<Transaction>>(
  TransactionsNotifier.new,
);
