/// Row storage used on web. Implemented with IndexedDB (see web_store_web.dart),
/// which has far more room than the ~5 MB browser localStorage limit.
abstract class WebStore {
  /// True once the tables have been created (and migrated or seeded).
  Future<bool> isInitialized();
  Future<void> markInitialized();
  Future<List<Map<String, Object?>>> all(String table);

  /// Inserts or replaces one row (rows are keyed by their `id`).
  Future<void> put(String table, Map<String, Object?> row);

  /// Replaces the whole table with [rows].
  Future<void> replaceTable(String table, List<Map<String, Object?>> rows);
}
