import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';

/// Offline-first repository shared by all synced entities (transactions,
/// accounts, budgets).
///
/// Reads come from the local cache. Writes go to the cache first (flagged
/// dirty), then [sync] pushes dirty rows to Supabase and pulls the latest
/// server state (last-write-wins). Network failures are swallowed so dirty
/// rows simply retry on the next sync.
class OfflineSyncRepository<T> {
  OfflineSyncRepository({required this.local, required this.remote});

  final SyncedLocalTable<T> local;
  final SyncedRemoteTable<T> remote;

  Future<List<T>> getCached(String userId) => local.getAll(userId);

  Future<void> add(T item, String userId) =>
      local.upsert(item, userId, isDirty: true);

  Future<void> update(T item, String userId) =>
      local.upsert(item, userId, isDirty: true);

  Future<void> remove(String id) => local.markDeleted(id);

  Future<List<T>> sync(String userId) async {
    try {
      // 1. Push local changes.
      final dirty = await local.getDirty(userId);
      for (final row in dirty) {
        final id = row['id'] as String;
        if ((row['is_deleted'] as int) == 1) {
          await remote.delete(id, userId);
          await local.deleteLocal(id);
        } else {
          await remote.upsert(local.fromMap(row), userId);
          await local.clearDirty(id);
        }
      }

      // 2. Pull server state into the cache.
      final remoteItems = await remote.fetch(userId);
      for (final item in remoteItems) {
        await local.upsertFromRemote(item, userId);
      }
    } catch (_) {
      // Offline or transient error: keep the cache; dirty rows retry later.
    }
    return local.getAll(userId);
  }
}
