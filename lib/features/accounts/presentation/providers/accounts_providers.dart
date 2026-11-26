import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/features/accounts/domain/account.dart';
import 'package:flutter_application_2/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

final accountsRepositoryProvider =
    Provider<OfflineSyncRepository<Account>>((ref) {
  return OfflineSyncRepository<Account>(
    local: SyncedLocalTable<Account>(
      database: ref.watch(appDatabaseProvider),
      tableName: 'accounts',
      toMap: (a) => a.toMap(),
      fromMap: Account.fromMap,
      orderBy: 'name ASC',
    ),
    remote: SyncedRemoteTable<Account>(
      client: ref.watch(supabaseClientProvider),
      tableName: 'accounts',
      toRemoteMap: (a, userId) => a.toRemoteMap(userId),
      fromRemoteMap: Account.fromRemoteMap,
    ),
  );
});

/// Accounts list with background sync, rebuilt on user change.
class AccountsNotifier extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];
    final repo = ref.watch(accountsRepositoryProvider);
    final cached = await repo.getCached(userId);
    _syncInBackground(userId);
    return cached;
  }

  Future<void> _syncInBackground(String userId) async {
    final repo = ref.read(accountsRepositoryProvider);
    final fresh = await repo.sync(userId);
    if (ref.read(currentUserIdProvider) == userId) {
      state = AsyncData(fresh);
    }
  }

  Future<void> add(Account account) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(accountsRepositoryProvider);
    await repo.add(account, userId);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }

  Future<void> edit(Account account) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(accountsRepositoryProvider);
    await repo.update(account, userId);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }

  Future<void> delete(String id) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final repo = ref.read(accountsRepositoryProvider);
    await repo.remove(id);
    state = AsyncData(await repo.getCached(userId));
    _syncInBackground(userId);
  }
}

final accountsNotifierProvider =
    AsyncNotifierProvider<AccountsNotifier, List<Account>>(
  AccountsNotifier.new,
);

final accountsListProvider = Provider<List<Account>>((ref) {
  return ref.watch(accountsNotifierProvider).valueOrNull ?? const [];
});

/// Live balance per account id: opening balance adjusted by every transaction
/// that touches the account (including transfers in/out).
final accountBalancesProvider = Provider<Map<String, double>>((ref) {
  final accounts = ref.watch(accountsListProvider);
  final txns = ref.watch(transactionsNotifierProvider).valueOrNull ?? const [];

  final balances = {for (final a in accounts) a.id: a.openingBalance};

  for (final Transaction t in txns) {
    // Outgoing side (source account).
    if (t.accountId != null && balances.containsKey(t.accountId)) {
      balances[t.accountId!] = balances[t.accountId]! + t.signedAmount;
    }
    // Incoming side of a transfer (destination account).
    if (t.isTransfer &&
        t.transferAccountId != null &&
        balances.containsKey(t.transferAccountId)) {
      balances[t.transferAccountId!] =
          balances[t.transferAccountId]! + t.amount;
    }
  }
  return balances;
});

/// Sum of all account balances (net worth).
final netWorthProvider = Provider<double>((ref) {
  final balances = ref.watch(accountBalancesProvider);
  return balances.values.fold(0.0, (sum, b) => sum + b);
});

/// Convenience lookup by id (null-safe).
final accountByIdProvider = Provider.family<Account?, String?>((ref, id) {
  if (id == null) return null;
  final accounts = ref.watch(accountsListProvider);
  for (final a in accounts) {
    if (a.id == id) return a;
  }
  return null;
});
