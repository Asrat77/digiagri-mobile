import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:sembast/src/type.dart' as SB;
import 'package:sembast/sembast_io.dart' as SBIO;
import 'package:smashlibs/smashlibs.dart';
import 'package:path/path.dart' hide context;
import 'package:path_provider/path_provider.dart';

/// A helper class for cache related bits.
class DigiAgriCache implements ISmashCache {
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

  late SBIO.StoreRef<String, dynamic> registryStore;

  SBIO.Database? db;
  var storesMap = <String, SBIO.StoreRef>{};

  @override
  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = join(dir.path, 'digiagriapp_cache.db');
    db = await SBIO.databaseFactoryIo.openDatabase(dbPath);

    // Initialize or get the registry store
    registryStore = SBIO.stringMapStoreFactory.store(REGISTRY_STORE_NAME);

    var storesListRecord =
        await registryStore!.record(REGISTRY_STORE_LIST_KEY).get(db!);
    // init stores map with it
    if (storesListRecord != null && storesListRecord is List<String>) {
      for (var storeName in storesListRecord) {
        storesMap[storeName] = SBIO.StoreRef<String, dynamic>.main();
      }
    }
  }

  Future<SBIO.StoreRef<SB.Key?, SB.Value?>?> _getStore(String storeName,
      {bool createIfNotExists = true}) async {
    if (!storesMap.containsKey(storeName) && createIfNotExists) {
      storesMap[storeName] = SBIO.StoreRef<String, dynamic>.main();
      // also add it to the registry store
      await addToRegistry(storeName);
    }
    return storesMap[storeName];
  }

  Future<void> addToRegistry(String storeName) async {
    var storesListRecord =
        await registryStore.record(REGISTRY_STORE_LIST_KEY).get(db!);
    if (storesListRecord == null || storesListRecord is! List<String>) {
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
    var store = await _getStore(storeName ?? "default");
    if (store != null) {
      await store.drop(db!);
      storesMap.remove(storeName ?? "default");
    }
    // and now also for each store in storesMap
    for (var store in storesMap.values) {
      await store.drop(db!);
      // also remove it from the registry
    }
    await registryStore.record(REGISTRY_STORE_LIST_KEY).put(db!, <String>[]);
  }

  @override
  Future<dynamic> get(String key, {String? storeName}) async {
    if (db == null) throw Exception('Cache database not initialized');
    var store = await _getStore(storeName ?? "default");
    if (store != null) {
      var object = await store.record(key).get(db!);
      return object;
    }
    return null;
  }

  @override
  Future<void> put(String key, dynamic value, {String? storeName}) async {
    if (db == null) throw Exception('Cache database not initialized');
    var store = await _getStore(storeName ?? "default");
    if (store != null) {
      await store.record(key).put(db!, value);
    }
  }

  /// Helper method to clear the cache base on the selection state, being it
  /// subfield, field or farm level.
  static Future<String?> clearCacheBySelectionState(
      BuildContext context) async {
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    // check if a subfield is selected
    var subfieldId = selectionState.subfield?.id;
    var fieldId = selectionState.field?.id;
    var farmId = selectionState.farm.id;
    var storeName = null;
    if (subfieldId != null) {
      storeName = DigiAgriCache.SUBFIELD_STORE_PREFIX + subfieldId.toString();
    } else if (fieldId != null) {
      storeName = DigiAgriCache.FIELD_STORE_PREFIX + fieldId.toString();
    } else {
      storeName = DigiAgriCache.FARM_STORE_PREFIX + farmId.toString();
    }
    await SmashCache().clear(cacheName: storeName);
    return storeName;
  }

  static Future<void> clearFarmCache(farmId) async {
    await SmashCache()
        .clear(cacheName: DigiAgriCache.FARM_STORE_PREFIX + farmId.toString());
  }

  static Future<void> clearFieldCache(fieldId) async {
    await SmashCache().clear(
        cacheName: DigiAgriCache.FIELD_STORE_PREFIX + fieldId.toString());
  }

  static Future<void> clearSubfieldCache(subfieldId) async {
    await SmashCache().clear(
        cacheName: DigiAgriCache.SUBFIELD_STORE_PREFIX + subfieldId.toString());
  }

  /// Get data from the farm store
  ///
  /// Usually [key] will be the url used in the GET method.
  static Future<dynamic> getFarmData(String key, int farmId) async {
    return await SmashCache().get(key,
        cacheName: DigiAgriCache.FARM_STORE_PREFIX + farmId.toString());
  }

  /// Put data in the farm store
  ///
  /// Usually [key] will be the url used in the previous GET method.
  static Future<void> putFarmData(String key, int farmId, dynamic value) async {
    await SmashCache().put(key, value,
        cacheName: DigiAgriCache.FARM_STORE_PREFIX + farmId.toString());
  }

  /// Get data from the field store
  ///
  /// Usually [key] will be the url used in the GET method.
  static Future<dynamic> getFieldData(String key, int fieldId) async {
    return await SmashCache().get(key,
        cacheName: DigiAgriCache.FIELD_STORE_PREFIX + fieldId.toString());
  }

  /// Put data in the field store
  ///
  /// Usually [key] will be the url used in the previous GET method.
  static Future<void> putFieldData(
      String key, int fieldId, dynamic value) async {
    await SmashCache().put(key, value,
        cacheName: DigiAgriCache.FIELD_STORE_PREFIX + fieldId.toString());
  }

  /// Get data from the subfield store
  ///
  /// Usually [key] will be the url used in the GET method.
  static Future<dynamic> getSubfieldData(String key, int subfieldId) async {
    return await SmashCache().get(key,
        cacheName: DigiAgriCache.SUBFIELD_STORE_PREFIX + subfieldId.toString());
  }

  /// Put data in the subfield store
  ///
  /// Usually [key] will be the url used in the previous GET method.
  static Future<void> putSubfieldData(
      String key, int subfieldId, dynamic value) async {
    await SmashCache().put(key, value,
        cacheName: DigiAgriCache.SUBFIELD_STORE_PREFIX + subfieldId.toString());
  }
}
