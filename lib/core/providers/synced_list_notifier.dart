import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/features/auth/presentation/providers/auth_providers.dart';

/// Reusable AsyncNotifier for a user-scoped, offline-synced list.
///
/// Subclasses provide [repository] (read from a Provider via [ref]) and may
/// override [onChanged] to run side effects (e.g. scheduling reminders) after
/// the list changes. Rebuilds automatically when the signed-in user changes.
abstract class SyncedListNotifier<T> extends AsyncNotifier<List<T>> {
  OfflineSyncRepository<T> get repository;

  /// Called after every successful load/sync/mutation with the latest list.
  Future<void> onChanged(List<T> items) async {}

  @override
  Future<List<T>> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return const [];
    final cached = await repository.getCached(userId);
    _syncInBackground(userId);
    return cached;
  }

  Future<void> _syncInBackground(String userId) async {
    final fresh = await repository.sync(userId);
    if (ref.read(currentUserIdProvider) == userId) {
      state = AsyncData(fresh);
      await onChanged(fresh);
    }
  }

  Future<void> _applyThenSync(
    String userId,
    Future<void> Function() action,
  ) async {
    await action();
    final list = await repository.getCached(userId);
    state = AsyncData(list);
    await onChanged(list);
    _syncInBackground(userId);
  }

  Future<void> add(T item) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await _applyThenSync(userId, () => repository.add(item, userId));
  }

  Future<void> edit(T item) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await _applyThenSync(userId, () => repository.update(item, userId));
  }

  Future<void> delete(String id) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await _applyThenSync(userId, () => repository.remove(id));
  }
}
