import 'package:supabase_flutter/supabase_flutter.dart';

/// Generic Supabase access for an offline-synced table. RLS scopes rows to the
/// user; we also filter by user_id explicitly.
class SyncedRemoteTable<T> {
  SyncedRemoteTable({
    required SupabaseClient client,
    required this.tableName,
    required this.toRemoteMap,
    required this.fromRemoteMap,
  }) : _client = client;

  final SupabaseClient _client;
  final String tableName;
  final Map<String, dynamic> Function(T, String userId) toRemoteMap;
  final T Function(Map<String, dynamic>) fromRemoteMap;

  Future<List<T>> fetch(String userId) async {
    final data = await _client.from(tableName).select().eq('user_id', userId);
    return (data as List)
        .map((row) => fromRemoteMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<void> upsert(T item, String userId) async {
    await _client.from(tableName).upsert(toRemoteMap(item, userId));
  }

  Future<void> delete(String id, String userId) async {
    await _client.from(tableName).delete().eq('id', id).eq('user_id', userId);
  }
}
