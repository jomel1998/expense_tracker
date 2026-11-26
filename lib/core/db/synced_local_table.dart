import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:flutter_application_2/core/db/app_database.dart';

/// Generic local SQLite access for an offline-synced table.
///
/// Every synced table shares the same bookkeeping columns:
///  - user_id    : owner.
///  - is_dirty   : 1 = changed locally and not yet pushed.
///  - is_deleted : 1 = tombstone; pushed as a remote delete, then removed.
///
/// [toMap]/[fromMap] map the entity to/from its business columns (snake_case,
/// shared with Supabase). The bookkeeping columns are managed here.
class SyncedLocalTable<T> {
  SyncedLocalTable({
    required AppDatabase database,
    required this.tableName,
    required this.toMap,
    required this.fromMap,
    this.orderBy,
  }) : _database = database;

  final AppDatabase _database;
  final String tableName;
  final Map<String, dynamic> Function(T) toMap;
  final T Function(Map<String, dynamic>) fromMap;
  final String? orderBy;

  Future<Database> get _db => _database.database;

  Future<List<T>> getAll(String userId) async {
    final db = await _db;
    final rows = await db.query(
      tableName,
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
      orderBy: orderBy,
    );
    return rows.map(fromMap).toList();
  }

  Future<List<Map<String, dynamic>>> getDirty(String userId) async {
    final db = await _db;
    return db.query(
      tableName,
      where: 'user_id = ? AND is_dirty = 1',
      whereArgs: [userId],
    );
  }

  Future<void> upsert(
    T item,
    String userId, {
    bool isDirty = false,
    bool isDeleted = false,
  }) async {
    final db = await _db;
    await db.insert(
      tableName,
      {
        ...toMap(item),
        'user_id': userId,
        'is_dirty': isDirty ? 1 : 0,
        'is_deleted': isDeleted ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertFromRemote(T item, String userId) =>
      upsert(item, userId, isDirty: false, isDeleted: false);

  Future<void> markDeleted(String id) async {
    final db = await _db;
    await db.update(
      tableName,
      {
        'is_deleted': 1,
        'is_dirty': 1,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearDirty(String id) async {
    final db = await _db;
    await db.update(tableName, {'is_dirty': 0},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteLocal(String id) async {
    final db = await _db;
    await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }
}
