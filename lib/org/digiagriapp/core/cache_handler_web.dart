import 'package:sembast_web/sembast_web.dart' as SBWeb;
import 'package:sembast/sembast.dart' as SB;
import 'package:smashlibs/smashlibs.dart';

/// Web cache implementation using sembast_web (IndexedDB).
class WebDigiAgriCache implements ISmashCache {
  static const String FARM_STORE_PREFIX = 'FARM_';
  static const String FIELD_STORE_PREFIX = 'FIELD_';
  static const String SUBFIELD_STORE_PREFIX = 'SUBFIELD_';
  static const String DATA_STORE_PREFIX = 'DATA_';
  static const List<String> STORE_NAMES = [
    DATA_STORE_PREFIX,
    FARM_STORE_PREFIX,
    FIELD_STORE_PREFIX,
    SUBFIELD_STORE_PREFIX
  ];

  static const String REGISTRY_STORE_NAME = 'REGISTRY';
  static const String REGISTRY_STORE_LIST_KEY = 'REGISTRY_LIST_KEY';

  late SB.StoreRef<String, dynamic> registryStore;
  SB.Database? db;
  final storesMap = <String, SB.StoreRef<String, dynamic>>{};

  @override
  Future<void> init() async {
    db = await SBWeb.databaseFactoryWeb.openDatabase('digiagriapp_cache');
    registryStore = SB.stringMapStoreFactory.store(REGISTRY_STORE_NAME);

    final storesListRecord =
        await registryStore.record(REGISTRY_STORE_LIST_KEY).get(db!);
    if (storesListRecord != null && storesListRecord is List) {
      for (final storeName in storesListRecord) {
        storesMap[storeName.toString()] = SB.StoreRef<String, dynamic>.main();
      }
    }
  }

  Future<SB.StoreRef<dynamic, dynamic>?> _getStore(String storeName,
      {bool createIfNotExists = true}) async {
    if (!storesMap.containsKey(storeName) && createIfNotExists) {
      storesMap[storeName] = SB.StoreRef<String, dynamic>.main();
      await addToRegistry(storeName);
    }
    return storesMap[storeName];
  }

  Future<void> addToRegistry(String storeName) async {
    var storesListRecord =
        await registryStore.record(REGISTRY_STORE_LIST_KEY).get(db!);
    if (storesListRecord == null || storesListRecord is! List) {
      storesListRecord = [];
    }
    if (!storesListRecord.contains(storeName)) {
      storesListRecord.add(storeName);
      await registryStore
          .record(REGISTRY_STORE_LIST_KEY)
          .put(db!, storesListRecord);
    }
  }

  @override
  Future<void> clear({String? storeName}) async {
    if (db == null) throw Exception('Cache database not initialized');
    final store = await _getStore(storeName ?? 'default');
    if (store != null) {
      await store.drop(db!);
      storesMap.remove(storeName ?? 'default');
    }
    for (final store in storesMap.values) {
      await store.drop(db!);
    }
    await registryStore.record(REGISTRY_STORE_LIST_KEY).put(db!, <String>[]);
  }

  @override
  Future<dynamic> get(String key, {String? storeName}) async {
    if (db == null) throw Exception('Cache database not initialized');
    final store = await _getStore(storeName ?? 'default');
    if (store != null) {
      return await store.record(key).get(db!);
    }
    return null;
  }

  @override
  Future<void> put(String key, dynamic value, {String? storeName}) async {
    if (db == null) throw Exception('Cache database not initialized');
    final store = await _getStore(storeName ?? 'default');
    if (store != null) {
      await store.record(key).put(db!, value);
    }
  }
}
