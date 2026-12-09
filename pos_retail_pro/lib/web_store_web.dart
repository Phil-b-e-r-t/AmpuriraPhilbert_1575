import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';
import 'web_store.dart';

class _SembastWebStore implements WebStore {
  final Database _db;
  _SembastWebStore(this._db);

  final _meta = stringMapStoreFactory.store('meta');
  StoreRef<String, Map<String, Object?>> _table(String name) => stringMapStoreFactory.store(name);

  @override
  Future<bool> isInitialized() async => (await _meta.record('state').get(_db))?['init'] == true;

  @override
  Future<void> markInitialized() async {
    await _meta.record('state').put(_db, {'init': true});
  }

  @override
  Future<List<Map<String, Object?>>> all(String table) async {
    final rows = await _table(table).find(_db);
    return [for (final r in rows) Map<String, Object?>.from(r.value)];
  }

  @override
  Future<void> put(String table, Map<String, Object?> row) async {
    await _table(table).record(row['id'] as String).put(_db, row);
  }

  @override
  Future<void> replaceTable(String table, List<Map<String, Object?>> rows) async {
    final store = _table(table);
    await _db.transaction((txn) async {
      await store.delete(txn);
      for (final row in rows) {
        await store.record(row['id'] as String).put(txn, row);
      }
    });
  }
}

Future<WebStore> openWebStore() async =>
    _SembastWebStore(await databaseFactoryWeb.openDatabase('pos_retail_pro'));
