// ignore_for_file: constant_identifier_names

import 'dart:async';
import 'dart:convert';
import 'package:DigiAgriApp/main.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/CacheHandler.dart';
import 'package:http/http.dart' as http;
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/functions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:smashlibs/smashlibs.dart';

final _serverVersionUrl = "version/";
final _tokenUrlOld = "api/token-auth/";
final _tokenUrl = "api/rest-auth/login/";
final _userInfoUrl = "api/rest-auth/user/";
final _userRegistrationUrl = "api/rest-auth/registration/";
final _baseUrl = 'api/{}';
final _farmsUrl = _baseUrl + '/farms/{}';
final _farmUsersUrl = _baseUrl + '/farms/{}/users';
final _experimentsUrl = _farmsUrl + '/experiments/{}';
final _thesisexperimentUrl = _experimentsUrl + '/thesis/{}';
final _thesisplantexperimentUrl = _experimentsUrl + '/thesisplants/{}';
final _thesisPlantUrl = _farmsUrl + '/thesisplants/{}';
final _poleUrl = _farmsUrl + '/poles/{}';
final _fieldsUrl = _farmsUrl + '/fields/{}';
final _fieldChartUrl = _fieldsUrl + '/chart/{}';
final _fieldRemoteChartUrl = _fieldsUrl + '/remotechart/';
final _fieldRowsUrl = _fieldsUrl + '/rows/{}';
final _fieldImagesUrl = _fieldsUrl + '/images/';
final _fieldPlantsUrl = _fieldsUrl + '/plants/{}';
final _fieldIrrigationsUrl = _fieldsUrl + '/irrigations/{}';
final _fieldRowPlantsUrl = _fieldRowsUrl + '/plants/{}';
final _fieldMaterialsUrl = _fieldsUrl + '/materials/{}';
final _fieldOperationsUrl = _fieldsUrl + '/operations/{}';
final _fieldTreatmentUrl = _fieldsUrl + '/treatments/{}';
final _fieldObservationUrl = _fieldsUrl + '/observations/{}';
final _fieldMeasureUrl = _fieldsUrl + '/measures/{}';
final _fieldExperimentsUrl = _fieldsUrl + '/experiments/{}';
final _fieldThesisPlantUrl = _fieldsUrl + '/thesisplants/{}';
final _fieldPoleUrl = _fieldsUrl + '/poles/{}';
final _subfieldsUrl = _fieldsUrl + '/subfields/{}';
final _subfieldIrrigationsUrl = _subfieldsUrl + '/irrigations/{}';
final _subfieldRowsUrl = _subfieldsUrl + '/rows/{}';
final _subfieldPlantsUrl = _subfieldsUrl + '/plants/{}';
final _subfieldRowsPlantsUrl = _subfieldRowsUrl + '/plants/{}';
final _subfieldOperationUrl = _subfieldsUrl + '/operations/{}';
final _subfieldTreatmentUrl = _subfieldsUrl + '/treatments/{}';
final _subfieldMaterialsUrl = _subfieldsUrl + '/materials/{}';
final _subfieldObservationUrl = _subfieldsUrl + '/observations/{}';
final _subfieldMeasureUrl = _subfieldsUrl + '/measures/{}';
final _subfieldExperimentsUrl = _subfieldsUrl + '/experiments/{}';
final _subfieldThesisPlantUrl = _subfieldsUrl + '/thesisplants/{}';
final _subfieldPoleUrl = _subfieldsUrl + '/poles/{}';
final _rowMaterialsUrl = _fieldRowsUrl + '/materials/{}';
final _rowSubfieldMaterialsUrl = _subfieldRowsUrl + '/materials/{}';
final _rowIrrigationsUrl = _fieldRowsUrl + '/irrigations/{}';
final _rowSubfieldIrrigationsUrl = _subfieldRowsUrl + '/irrigations/{}';
final _rowChartUrl = _fieldRowsUrl + '/chart/{}';
final _rowOperationUrl = _fieldRowsUrl + '/operations/{}';
final _rowSubfieldOperationUrl = _subfieldRowsUrl + '/operations/{}';
final _rowTreatmentUrl = _fieldRowsUrl + '/treatments/{}';
final _rowSubfieldTreatmentUrl = _subfieldRowsUrl + '/treatments/{}';
final _rowObservationUrl = _fieldRowsUrl + '/observations/{}';
final _rowMeasureUrl = _fieldRowsUrl + '/measures/{}';
final _rowSubfieldObservationUrl = _subfieldRowsUrl + '/observations/{}';
final _rowSubfieldMeasureUrl = _subfieldRowsUrl + '/measures/{}';
final _rowExperimentsUrl = _fieldRowsUrl + '/experiments/{}';
final _rowThesisPlantUrl = _fieldRowsUrl + '/thesisplants/{}';
final _rowSubfieldExperimentsUrl = _subfieldRowsUrl + '/experiments/{}';
final _rowSubfieldThesisPlantUrl = _subfieldRowsUrl + '/thesisplants/{}';
final _rowPoleUrl = _fieldRowsUrl + '/poles/{}';
final _rowSubfieldPoleUrl = _subfieldRowsUrl + '/poles/{}';
final _plantFieldMaterialsUrl = _fieldPlantsUrl + '/materials/{}';
final _plantFieldRowMaterialUrl = _fieldRowPlantsUrl + '/materials/{}';
final _plantSubfieldRowMaterialUrl = _subfieldRowsPlantsUrl + '/materials/{}';
final _plantSubfieldMaterialUrl = _subfieldPlantsUrl + '/materials/{}';
final _plantSubfieldRowOperationUrl = _subfieldRowsPlantsUrl + '/operations/{}';
final _plantSubfieldOperationUrl = _subfieldPlantsUrl + '/operations/{}';
final _plantFieldOperationUrl = _fieldPlantsUrl + '/operations/{}';
final _plantFieldRowOperationUrl = _fieldRowPlantsUrl + '/operations/{}';
final _plantFieldTreatmentUrl = _fieldPlantsUrl + '/treatments/{}';
final _plantFieldRowTreatmentUrl = _fieldRowPlantsUrl + '/treatments/{}';
final _plantSubfieldTreatmentUrl = _subfieldPlantsUrl + '/treatments/{}';
final _plantSubfieldRowTreatmentUrl = _subfieldRowsPlantsUrl + '/treatments/{}';
final _plantFieldObservationsUrl = _fieldPlantsUrl + '/observations/{}';
final _plantFieldRowObservationUrl = _fieldRowPlantsUrl + '/observations/{}';
final _plantSubfieldRowObservationUrl =
    _subfieldRowsPlantsUrl + '/observations/{}';
final _plantSubfieldObservationUrl = _subfieldPlantsUrl + '/observations/{}';
final _plantFieldMeasureUrl = _fieldPlantsUrl + '/measures/{}';
final _plantFieldRowMeasureUrl = _fieldRowPlantsUrl + '/measures/{}';
final _plantSubfieldRowMeasureUrl = _subfieldRowsPlantsUrl + '/measures/{}';
final _plantSubfieldMeasureUrl = _subfieldPlantsUrl + '/measures/{}';
final _plantFieldExperimentsUrl = _fieldPlantsUrl + '/experiments/{}';
final _plantFieldThesisPlantUrl = _fieldPlantsUrl + '/thesisplants/{}';
final _plantSubfieldExperimentsUrl = _subfieldPlantsUrl + '/experiments/{}';
final _plantSubfieldThesisPlantUrl = _subfieldPlantsUrl + '/thesisplants/{}';
final _plantFieldRowExperimentsUrl = _fieldRowPlantsUrl + '/experiments/{}';
final _plantFieldRowThesisPlantUrl = _fieldRowPlantsUrl + '/thesisplants/{}';
final _plantSubfieldRowExperimentsUrl =
    _subfieldRowsPlantsUrl + '/experiments/{}';
final _plantSubfieldRowThesisPlantUrl =
    _subfieldRowsPlantsUrl + '/thesisplants/{}';
final _plantFieldImageUrl = _fieldPlantsUrl + '/images/{}';
final _plantSubFieldImageUrl = _subfieldPlantsUrl + '/images/{}';
final _plantFieldRowImageUrl = _fieldRowPlantsUrl + '/images/{}';
final _plantSubFieldRowImageUrl = _subfieldRowsPlantsUrl + '/images/{}';
final _plantChartUrl = _fieldPlantsUrl + '/chart/{}';
final _remoteBands = _baseUrl + '/remote-bands/{}';
final _farmRemoteSensors = _baseUrl + '/remote-sensors/{}';
final _onlyFarmRemoteSensorsUrl = _farmsUrl + '/remote-sensors/';
final _formsUrl = _baseUrl + '/forms/';
final _measureTypesUrl = _baseUrl + '/measuretypes/';
final _operationTypesUrl = _baseUrl + '/operationtypes/';
final _adversitysUrl = _baseUrl + '/adversitys/';
final _machineryUrl = _farmsUrl + '/machinerys/{}';
// this url need the GET parameter 'plants' with a list of plants ID like '?plants=1,2,3,4'
final _plantDead = _farmsUrl + '/plantdead/delete/';
final _imagesPredictInsectsUrl = _baseUrl + '/images-predict-insects/';
final _imagesUploadUrl = _baseUrl + '/images-upload/';
final apiVersion = "v1";

/// The main API object for the project.
///
/// Use this to get the data for the main objects (farms, fields, etc).
class FemApi extends ApiUtils {
  static const FEMAPI_KEY_USERNAME = "femapi_username";
  static const FEMAPI_KEY_PASSWORD = "femapi_password";
  static const FEMAPI_KEY_BASEURL = "femapi_baseurl";
  static const FEMAPI_KEY_TOKEN = "femapi_token";
  static const FEMAPI_KEY_REMOTEBAND = "femapi_remoteband";
  static const FEMAPI_KEY_REMOTEBAND_SELECTED = "femapi_remoteband_selected";
  static const FEMAPI_KEY_REMOTESENSOR = "femapi_sensor";
  static const FEMAPI_KEY_REMOTESENSOR_SELECTED = "femapi_sensor_selected";
  static const APP_ALL_PLANTS = "app_plants";
  static const APP_ALL_ROWS = "field_rows";
  static const APP_SUBFIELD_PLANTS = "subfield_plants";
  static const APP_ALL_CHARTS = "app_charts";
  static const APP_EXPAND_COLLAPSABLE = "app_collapsable";
  static const APP_ALL_INFO = "true";
  static const DEFAULT_BACKGROUND_MAP_NAME = "ESRI Satellite";
  static const APP_FIRST_WINDOW = "list";
  static const APP_ROW_FILTER = "multi";
  static const MAP_ROTATION = "false";
  static const CHART_DAYS_NUMBER = "chart_days";
  static const USER_LANG = "en";

  Future<String?> registerNewUser(String serverUrl, Map<String, String> dataMap,
      Map<String, dynamic>? error) async {
    var url = _userRegistrationUrl;
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    if (!serverUrl.endsWith("/")) {
      serverUrl = serverUrl + "/";
    }
    Uri uri = Uri.parse(serverUrl + url);

    http.Response response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(dataMap),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return response.body;
    } else {
      if (error != null) {
        error.putIfAbsent(
            "error",
            () =>
                "An error occurred while posting data to the server: ${response.body}");
      }
      return null;
    }
  }

  Future<int?> getUserId({Map<String, dynamic>? error}) async {
    Map<String, dynamic>? formsData = await doGet(_userInfoUrl, error: error);
    if ((error != null && error.isNotEmpty) || formsData == null) {
      return null;
    }
    if (formsData.isNotEmpty) {
      return formsData['pk'];
    }
    return null;
  }

  /// Get the list of available forms from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<FemForm>> getForms({Map<String, dynamic>? error}) async {
    var url = _formsUrl.format([apiVersion]);
    // if (!url.endsWith("/")) {
    //   url = url + "/";
    // }
    Map<String, dynamic>? formsData = await doGet(url, error: error);
    if ((error != null && error.isNotEmpty) || formsData == null) {
      return <FemForm>[];
    }
    if (formsData.isNotEmpty) {
      List<dynamic> dataList = formsData['data'];
      return dataList.map((formMap) {
        final mutableFormMap =
            _deepMutableJson(formMap) as Map<String, dynamic>;
        _localizeFormLabels(mutableFormMap);
        var name = mutableFormMap['formname'];
        return FemForm(name, jsonEncode(mutableFormMap));
      }).toList();
    }
    return <FemForm>[];
  }

  dynamic _deepMutableJson(dynamic value) {
    if (value is Map) {
      final output = <String, dynamic>{};
      value.forEach((key, val) {
        output[key.toString()] = _deepMutableJson(val);
      });
      return output;
    }
    if (value is List) {
      return value.map((e) => _deepMutableJson(e)).toList();
    }
    return value;
  }

  void _localizeFormLabels(Map<String, dynamic> formMap) {
    if (formMap["formname"] != "Farm") {
      return;
    }

    final formItems = formMap["formitems"];
    if (formItems is! List) {
      return;
    }

    for (final item in formItems) {
      if (item is! Map) {
        continue;
      }
      final key = item["key"]?.toString();
      if (key == null) {
        continue;
      }

      if (key == "municipality") {
        item["label"] = "Municipality (legacy)";
        item["type"] = "hidden";
        item["isurlitem"] = false;
        item.remove("values");
      } else if (key == "region") {
        item["label"] = "Region";
      } else if (key == "zone") {
        item["label"] = "Zone";
      } else if (key == "woreda") {
        item["label"] = "Woreda";
      } else if (key == "kebele") {
        item["label"] = "Kebele";
      } else if (key == "turmi_id") {
        item["label"] = "TURMI ID";
      } else if (key == "boundary") {
        item["label"] = "Farm boundary";
        item["type"] = "multipolygon";
      }
    }
  }

  /// Get the list of farms from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<Farm>> getFarms(
      {int? farmId, Map<String, dynamic>? error}) async {
    String farmIdStr = farmId != null ? farmId.toString() : "";
    var url = _farmsUrl.format([apiVersion, farmIdStr]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic farmsList = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <Farm>[];
    }
    if (farmId != null) {
      return [Farm()..populateFromMap(farmsList)];
    }
    if (farmsList is List) {
      return farmsList.map((e) => Farm()..populateFromMap(e)).toList();
    }
    return <Farm>[];
  }

  /// Get the list of users for a farm from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<User>> getUsers(farmId,
      {userId, Map<String, dynamic>? error}) async {
    userId ??= "";
    var url = _farmUsersUrl
        .format([apiVersion, farmId.toString(), userId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic usersList = await doGet(url, error: error);

    if (error != null && error.isNotEmpty) {
      return <User>[];
    }
    if (usersList is List) {
      return usersList.map((e) => User()..populateFromMap(e)).toList();
    }

    return <User>[];
  }

  /// Get the list of fields from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<Field>> getFields(farmId,
      {fieldId, Map<String, dynamic>? error}) async {
    fieldId ??= "";
    var url =
        _fieldsUrl.format([apiVersion, farmId.toString(), fieldId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic fieldsList = await DigiAgriCache.getFarmData(url, farmId);
    if (fieldsList == null) {
      // If cache is empty, fetch from server
      fieldsList = await doGet(url, error: error);
      if (fieldsList != null) {
        await DigiAgriCache.putFarmData(url, farmId, fieldsList);
      }
    }
    if (fieldsList == null || (error != null && error.isNotEmpty)) {
      return <Field>[];
    }
    if (fieldsList is List) {
      return fieldsList.map((e) => Field()..populateFromMap(e)).toList();
    } else {
      return [Field()..populateFromMap(fieldsList)];
    }
  }

  Future<void> postField(farmId, dataMap, {Map<String, dynamic>? error}) async {
    var url = _fieldsUrl.format([apiVersion, farmId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPost(url, dataMap, error: error);

    await DigiAgriCache.clearFarmCache(farmId);
  }

  Future<void> putField(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url =
        _fieldsUrl.format([apiVersion, farmId.toString(), fieldId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);

    await DigiAgriCache.clearFarmCache(farmId);
  }

  Future<void> postFarm(dataMap, {Map<String, dynamic>? error}) async {
    var url = _farmsUrl.format([apiVersion, ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertFarm(dataMap);
    await doPost(url, dataMap, error: error);
    var forms = await getForms(error: error);
    await FemForm.saveForms(forms);
  }

  Future<void> putFarm(farmId, dataMap, {Map<String, dynamic>? error}) async {
    var url = _farmsUrl.format([apiVersion, farmId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);
  }

  /// Get the list of subfield for a field from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<SubField>> getSubfield(farmId, fieldId,
      {subfieldId, Map<String, dynamic>? error}) async {
    subfieldId ??= "";
    var url = _subfieldsUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      subfieldId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic subfieldsList = await DigiAgriCache.getFieldData(url, fieldId);
    if (subfieldsList == null) {
      subfieldsList = await doGet(url, error: error);
      if (subfieldsList != null) {
        await DigiAgriCache.putFieldData(url, fieldId, subfieldsList);
      }
    }
    if (error != null && error.isNotEmpty) {
      return <SubField>[];
    }
    if (subfieldsList is List) {
      return subfieldsList.map((e) => SubField()..populateFromMap(e)).toList();
    } else {
      return [SubField()..populateFromMap(subfieldsList)];
    }
  }

  Future<void> postSubfield(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _subfieldsUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertSubfield(dataMap);
    await doPost(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  Future<void> putSubfield(farmId, fieldId, subfieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _subfieldsUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      subfieldId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  /// Get the list of rows for a field from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<FieldRow>> getRows(farmId, fieldId,
      {subfieldId, rowId, Map<String, dynamic>? error}) async {
    String url;
    if (rowId != null) {
      if (subfieldId != null) {
        url = _subfieldRowsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
        ]);
      } else {
        url = _fieldRowsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldRowsUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else {
      url = _fieldRowsUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    }
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic rowsList = subfieldId != null
        ? await DigiAgriCache.getSubfieldData(url, subfieldId)
        : await DigiAgriCache.getFieldData(url, fieldId);
    if (rowsList == null) {
      rowsList = await doGet(url, error: error);
      if (rowsList != null) {
        if (subfieldId != null) {
          await DigiAgriCache.putSubfieldData(url, subfieldId, rowsList);
        } else {
          await DigiAgriCache.putFieldData(url, fieldId, rowsList);
        }
      }
    }

    if (rowsList == null || (error != null && error.isNotEmpty)) {
      return <FieldRow>[];
    }
    if (rowsList is List) {
      return rowsList.map((e) => FieldRow()..populateFromMap(e)).toList();
    } else {
      return [FieldRow()..populateFromMap(rowsList)];
    }
  }

  Future<void> postRow(farmId, fieldId, dataMap,
      {subfieldId, Map<String, dynamic>? error}) async {
    // TODO Luca: add subfield option
    var url = _fieldRowsUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertRow(dataMap);
    await doPost(url, dataMap, error: error);

    if (subfieldId != null) {
      await DigiAgriCache.clearSubfieldCache(subfieldId);
    } else {
      await DigiAgriCache.clearFieldCache(fieldId);
    }
  }

  Future<void> putRow(farmId, fieldId, rowId, dataMap,
      {subfieldId, Map<String, dynamic>? error}) async {
    // TODO Luca: add subfield option
    var url = _fieldRowsUrl.format(
        [apiVersion, farmId.toString(), fieldId.toString(), rowId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);

    if (subfieldId != null) {
      await DigiAgriCache.clearSubfieldCache(subfieldId);
    } else {
      await DigiAgriCache.clearFieldCache(fieldId);
    }
  }

  /// Get the list of field chart data from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<ChartData>> getFieldData(farmId, fieldId,
      {day = 7, Map<String, dynamic>? error}) async {
    var url = _fieldChartUrl.format(
        [apiVersion, farmId.toString(), fieldId.toString(), day.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic dataMap = await DigiAgriCache.getFieldData(url, fieldId);
    if (dataMap == null) {
      // If cache is empty, fetch from server
      dataMap = await doGet(url, error: error);
      if (dataMap != null) {
        await DigiAgriCache.putFieldData(url, fieldId, dataMap);
      }
    }
    if (error != null && error.isNotEmpty) {
      return <ChartData>[];
    }
    List<ChartData> dataList = [];
    if (dataMap is Map) {
      for (var entry in dataMap.entries) {
        var map = {}..addAll(dataMap[entry.key]);
        map["title"] = entry.key;
        var data = ChartData().populateFromMap(map);
        dataList.add(data);
      }
    }

    return dataList;
  }

  /// Get the list of field chart data from the server.
  ///
  Future<List<ChartData>> getFieldRemoteChar(farmId, fieldId,
      {Map<String, dynamic>? error}) async {
    var url = _fieldRemoteChartUrl
        .format([apiVersion, farmId.toString(), fieldId.toString()]);
    dynamic dataMap = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <ChartData>[];
    }
    List<ChartData> dataList = [];
    if (dataMap is Map) {
      for (var entry in dataMap.entries) {
        var map = {}..addAll(dataMap[entry.key]);
        map["title"] = entry.key;
        var data = ChartData().populateFromMap(map);
        dataList.add(data);
      }
    }

    return dataList;
  }

  /// Get the list of images for a field from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<FieldImage>> getFieldImageIds(farmId, fieldId,
      {Map<String, dynamic>? error}) async {
    var url = _fieldImagesUrl
        .format([apiVersion, farmId.toString(), fieldId.toString()]);
    dynamic imageDataList = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <FieldImage>[];
    }
    List<FieldImage> idsList = [];
    if (imageDataList is List) {
      for (var dataMap in imageDataList) {
        if (dataMap is Map) {
          var id = dataMap['id'];
          var sensor = dataMap['sensor'];
          var ts = dataMap['time'];
          idsList.add(FieldImage()
            ..id = id
            ..sensor = sensor
            ..timestamp = ts);
        }
      }
    }
    return idsList;
  }

  String getFieldImageUrl(farmId, fieldId, imageId) {
    var url = _fieldImagesUrl
        .format([apiVersion, farmId.toString(), fieldId.toString()]);
    url = url + imageId.toString();
    String? baseUrl = getBaseUrl();
    url = baseUrl! + "/" + url;

    if (httpURL) {
      url = "http://" + url;
    } else {
      url = "https://" + url;
    }

    return url + "/";
  }

  Future<List<FieldImage>> getPlantImageIds(farmId, fieldId, plantId,
      {subfieldId, rowId, Map<String, dynamic>? error}) async {
    var url;
    if (rowId != null) {
      if (subfieldId != null) {
        // subfield row plant image
        url = _plantSubFieldRowImageUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          plantId.toString(),
          ""
        ]);
      } else {
        // field row plant image
        url = _plantFieldRowImageUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          plantId.toString(),
          ""
        ]);
      }
    } else if (subfieldId != null) {
      // subfield plant image
      url = _plantSubFieldImageUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        plantId.toString(),
        ""
      ]);
    } else {
      // field plant image
      url = _plantFieldImageUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        plantId.toString(),
        ""
      ]);
    }
    dynamic imageDataList = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <FieldImage>[];
    }
    List<FieldImage> idsList = [];
    if (imageDataList is List) {
      for (var dataMap in imageDataList) {
        if (dataMap is Map) {
          var id = dataMap['id'];
          var sensor = dataMap['sensor'];
          var ts = dataMap['time'];
          idsList.add(FieldImage()
            ..id = id
            ..sensor = sensor
            ..timestamp = ts);
        }
      }
    }
    return idsList;
  }

  String getPlantImageUrl(farmId, fieldId, plantId, imageId,
      {subfieldId, rowId}) {
    var url;
    if (rowId != null) {
      if (subfieldId != null) {
        // subfield row plant image
        url = _plantSubFieldRowImageUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          plantId.toString(),
          imageId.toString()
        ]);
      } else {
        // field row plant image
        url = _plantFieldRowImageUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          plantId.toString(),
          imageId.toString()
        ]);
      }
    } else if (subfieldId != null) {
      // subfield plant image
      url = _plantSubFieldImageUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        plantId.toString(),
        imageId.toString()
      ]);
    } else {
      // field plant image
      url = _plantFieldImageUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        plantId.toString(),
        imageId.toString()
      ]);
    }
    String? baseUrl = getBaseUrl();
    url = baseUrl! + "/" + url;

    if (httpURL) {
      url = "http://" + url;
    } else {
      url = "https://" + url;
    }

    return url + "/";
  }

  /// Get the images of a field from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<String> getFieldImage(farmId, fieldId, imageId,
      {Map<String, dynamic>? error}) async {
    var url = _fieldImagesUrl
        .format([apiVersion, farmId.toString(), fieldId.toString()]);
    url = url + imageId.toString() + "/";

    dynamic imageData = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return "";
    }
    if (imageData is Map) {
      return imageData['image'];
    }
    return "";
  }

  Future<dynamic> postFieldImage(imageData, farmId, fieldId,
      {Map<String, dynamic>? error}) async {
    var url = _fieldImagesUrl
        .format([apiVersion, farmId.toString(), fieldId.toString()]);

    dynamic response = await doPost(url, imageData, error: error);
    return response;
  }

  Future<dynamic> postPlantImage(imageData, farmId, fieldId, plantId,
      {Map<String, dynamic>? error}) async {
    var url = _plantFieldImageUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      plantId.toString(),
      ""
    ]);

    dynamic response = await doPost(url, imageData, error: error);
    return response;
  }

  Future<dynamic> postImage(imageData, {Map<String, dynamic>? error}) async {
    var url = _imagesUploadUrl.format([apiVersion]);

    dynamic response = await doPost(url, imageData, error: error);
    return response;
  }

  Future<dynamic> postPredictInsectsImage(data,
      {Map<String, dynamic>? error}) async {
    var url = _imagesPredictInsectsUrl.format([apiVersion]);

    dynamic response = await doPost(url, data, error: error);
    return response;
  }

  Future<dynamic> postSensor(data, farmId,
      {Map<String, dynamic>? error}) async {
    var url = _onlyFarmRemoteSensorsUrl.format([apiVersion, farmId.toString()]);

    dynamic response = await doPost(url, data, error: error);
    return response;
  }

  Future<dynamic> postSensorNoFarm(data, {Map<String, dynamic>? error}) async {
    var url = _farmRemoteSensors.format([apiVersion, ""]);

    dynamic response = await doPost(url, data, error: error);
    return response;
  }

  Future<List<RemoteSensor>> getSensorNoFarm(
      {Map<String, dynamic>? error}) async {
    var url = _farmRemoteSensors.format([apiVersion, ""]);

    List<dynamic> response = await doGet(url, error: error);
    List<RemoteSensor> remoteSensors = [];
    for (var sensorDict in response) {
      RemoteSensor remoteSensor = RemoteSensor().populateFromMap(sensorDict);
      remoteSensors.add(remoteSensor);
    }
    return remoteSensors;
  }

  /// Get the list of row chart data from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<ChartData>> getRowData(farmId, fieldId, rowId,
      {day = 7, Map<String, dynamic>? error}) async {
    var url = _rowChartUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      rowId.toString(),
      day.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic dataMap = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <ChartData>[];
    }
    List<ChartData> dataList = [];
    if (dataMap is Map) {
      for (var entry in dataMap.entries) {
        var map = {}..addAll(dataMap[entry.key]);
        map["title"] = entry.key;
        var data = ChartData().populateFromMap(map);
        dataList.add(data);
      }
    }

    return dataList;
  }

  Future<List<ChartData>> getPlantData(farmId, fieldId, rowId, plantId,
      {day = 7, Map<String, dynamic>? error}) async {
    var url = _plantChartUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      rowId.toString(),
      plantId.toString(),
      day.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic dataMap = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <ChartData>[];
    }
    List<ChartData> dataList = [];
    if (dataMap is Map) {
      for (var entry in dataMap.entries) {
        var map = {}..addAll(dataMap[entry.key]);
        map["title"] = entry.key;
        var data = ChartData().populateFromMap(map);
        dataList.add(data);
      }
    }

    return dataList;
  }

  /// Get the list of plants from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<FieldPlant>> getPlants(farmId, fieldId,
      {subfieldId, rowId, plantId, Map<String, dynamic>? error}) async {
    String url;
    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _subfieldRowsPlantsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
          ]);
        } else {
          url = _fieldRowPlantsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _subfieldPlantsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            plantId.toString(),
          ]);
        } else {
          url = _fieldPlantsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString()
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _subfieldRowsPlantsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _fieldRowPlantsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldPlantsUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else {
      url = _fieldPlantsUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    }
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic plantsList = subfieldId != null
        ? await DigiAgriCache.getSubfieldData(url, subfieldId)
        : await DigiAgriCache.getFieldData(url, fieldId);
    if (plantsList == null) {
      plantsList = await doGet(url, error: error);
      if (plantsList != null) {
        if (subfieldId != null) {
          await DigiAgriCache.putSubfieldData(url, subfieldId, plantsList);
        } else {
          await DigiAgriCache.putFieldData(url, fieldId, plantsList);
        }
      }
    }
    if (plantsList == null || (error != null && error.isNotEmpty)) {
      return <FieldPlant>[];
    }
    if (plantsList is List) {
      return plantsList.map((e) => FieldPlant()..populateFromMap(e)).toList();
    } else {
      return [FieldPlant()..populateFromMap(plantsList)];
    }
  }

  Future<void> postPlant(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldPlantsUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertPlant(dataMap);
    await doPost(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  Future<dynamic> deletePlants(
      int farmId, List<int> plantIds, Map<int, int> plantMaterialMap) async {
    var url = _plantDead.format([apiVersion, farmId.toString()]);

    return doDelete(url, parameters: {
      "plants": jsonEncode(plantIds
          .map(
            (plantId) => {
              "plant_id": plantId,
              "material_id": plantMaterialMap[plantId] ?? null,
            },
          )
          .toList())
    });
  }

  Future<void> putPlant(farmId, fieldId, plantId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldPlantsUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      plantId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  /// Get the list of material for a field, row, plant, from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  /// TODO add subfield
  Future<List<MaterialData>> getMaterials(farmId, fieldId,
      {subfieldId,
      rowId,
      plantId,
      materialId,
      Map<String, dynamic>? error}) async {
    String url;

    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _plantSubfieldRowMaterialUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        } else {
          url = _plantFieldRowMaterialUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _plantSubfieldMaterialUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            plantId.toString(),
            '',
          ]);
        } else {
          url = _plantFieldMaterialsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldMaterialsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _rowMaterialsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldMaterialsUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else {
      url = _fieldMaterialsUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    }

    if (!url.endsWith("/")) {
      url = url + "/";
    }

    if (materialId != null) {
      url = url + materialId.toString() + "/";
    }
    dynamic materialsList = await doGet(url, error: error);
    if ((error != null && error.isNotEmpty) || materialsList == null) {
      return <MaterialData>[];
    }
    if (materialsList is List) {
      return materialsList
          .map((e) => MaterialData()..populateFromMap(e))
          .toList();
    } else {
      return [MaterialData()..populateFromMap(materialsList)];
    }
  }

  Future<void> postMaterial(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldMaterialsUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertMaterial(dataMap);
    await doPost(url, dataMap, error: error);
  }

  Future<void> putMaterial(farmId, fieldId, materialId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldMaterialsUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      materialId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);
  }

  /// Get the list of operation for a field, row, plant, from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.

  Future<List<OperationType>?> getOperationTypes(
      {Map<String, dynamic>? error}) async {
    String url = _operationTypesUrl.format([apiVersion]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }

    dynamic operationtypes = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return null;
    }
    if (operationtypes is List) {
      return operationtypes
          .map((e) => OperationType()..populateFromMap(e))
          .toList();
    }
    return [OperationType()..populateFromMap(operationtypes)];
  }

  Future<List<Operation>> getOperation(farmId, fieldId,
      {subfieldId,
      rowId,
      plantId,
      operationId,
      Map<String, dynamic>? error}) async {
    String url;

    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _plantSubfieldRowOperationUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        } else {
          url = _plantFieldRowOperationUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _plantSubfieldOperationUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            plantId.toString(),
            '',
          ]);
        } else {
          url = _plantFieldOperationUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldOperationUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _rowOperationUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldOperationUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else {
      url = _fieldOperationsUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    }

    if (!url.endsWith("/")) {
      url = url + "/";
    }

    if (operationId != null) {
      url = url + operationId.toString() + "/";
    }
    dynamic operationList = await DigiAgriCache.getFieldData(url, fieldId);
    if (operationList == null) {
      operationList = await doGet(url, error: error);
      if (operationList != null) {
        await DigiAgriCache.putFieldData(url, fieldId, operationList);
      }
    }
    if ((error != null && error.isNotEmpty) || operationList == null) {
      return <Operation>[];
    }
    if (operationList is List) {
      return operationList.map((e) => Operation()..populateFromMap(e)).toList();
    } else {
      return [Operation()..populateFromMap(operationList)];
    }
  }

  Future<void> postOperation(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldOperationsUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertOperation(dataMap);
    await doPost(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  Future<void> putOperation(farmId, fieldId, operationId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldOperationsUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      operationId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  /// Get the list of treatment for a field, row, plant, from the server.
  /// Add new treatment and modify existing one
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<Treatment>> getTreatment(farmId, fieldId,
      {subfieldId,
      rowId,
      plantId,
      treatmentId,
      Map<String, dynamic>? error}) async {
    String url;

    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _plantSubfieldRowTreatmentUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        } else {
          url = _plantFieldRowTreatmentUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _plantSubfieldTreatmentUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            plantId.toString(),
            '',
          ]);
        } else {
          url = _plantFieldTreatmentUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldTreatmentUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _rowTreatmentUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldTreatmentUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else {
      url = _fieldTreatmentUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    }

    if (!url.endsWith("/")) {
      url = url + "/";
    }

    if (treatmentId != null) {
      url = url + treatmentId.toString() + "/";
    }
    dynamic treatmentList = await doGet(url, error: error);
    if ((error != null && error.isNotEmpty) || treatmentList == null) {
      return <Treatment>[];
    }
    if (treatmentList is List) {
      return treatmentList.map((e) => Treatment()..populateFromMap(e)).toList();
    } else {
      return [Treatment()..populateFromMap(treatmentList)];
    }
  }

  Future<void> postTreatment(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldTreatmentUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertTreatment(dataMap);
    await doPost(url, dataMap, error: error);
  }

  Future<void> putTreatment(farmId, fieldId, treatmentId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldTreatmentUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      treatmentId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);
  }

  /// Get the list of irrigation for a field, subfield, row from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<IrrigationData>> getIrrigations(farmId, fieldId,
      {subfieldId, rowId, irrigationId, Map<String, dynamic>? error}) async {
    String url;
    if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldIrrigationsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          '',
        ]);
      } else {
        url = _rowIrrigationsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          '',
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldIrrigationsUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        '',
      ]);
    } else {
      url = _fieldIrrigationsUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        '',
      ]);
    }

    if (!url.endsWith("/")) {
      url = url + "/";
    }

    if (irrigationId != null) {
      url = url + irrigationId.toString() + "/";
    }
    dynamic irriList = await doGet(url, error: error);
    if (irriList == null || (error != null && error.isNotEmpty)) {
      return <IrrigationData>[];
    }
    if (irriList is List) {
      return irriList.map((e) => IrrigationData()..populateFromMap(e)).toList();
    } else {
      return [IrrigationData()..populateFromMap(irriList)];
    }
  }

  Future<void> postIrrigation(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldIrrigationsUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPost(url, dataMap, error: error);
  }

  Future<void> putIrrigation(farmId, fieldId, irrigationId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldIrrigationsUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      irrigationId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertIrrigation(dataMap);
    await doPut(url, dataMap, error: error);
  }

  /// Get the list of observation for a field, row, plant, from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<Observation>> getObservation(farmId, fieldId,
      {subfieldId,
      rowId,
      plantId,
      observationId,
      Map<String, dynamic>? error}) async {
    String url;

    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _plantSubfieldRowObservationUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        } else {
          url = _plantFieldRowObservationUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _plantSubfieldObservationUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            plantId.toString(),
            '',
          ]);
        } else {
          url = _plantFieldObservationsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldObservationUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _rowObservationUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldObservationUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else {
      url = _fieldObservationUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    }

    if (!url.endsWith("/")) {
      url = url + "/";
    }

    if (observationId != null) {
      url = url + observationId.toString() + "/";
    }
    dynamic observationList = await DigiAgriCache.getFieldData(url, fieldId);
    if (observationList == null) {
      observationList = await doGet(url, error: error);
      if (observationList != null) {
        await DigiAgriCache.putFieldData(url, fieldId, observationList);
      }
    }
    if ((error != null && error.isNotEmpty) || observationList == null) {
      return <Observation>[];
    }
    if (observationList is List) {
      return observationList
          .map((e) => Observation()..populateFromMap(e))
          .toList();
    } else {
      return [Observation()..populateFromMap(observationList)];
    }
  }

  Future<void> postObservation(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldObservationUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertObservation(dataMap);
    await doPost(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  Future<void> putObservation(farmId, fieldId, observationId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldObservationUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      observationId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  /// Get the list of observation for a field, row, plant, from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<Measure>> getMeasure(farmId, fieldId,
      {subfieldId,
      rowId,
      plantId,
      measureId,
      Map<String, dynamic>? error}) async {
    String url;

    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _plantSubfieldRowMeasureUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        } else {
          url = _plantFieldRowMeasureUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _plantSubfieldMeasureUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            plantId.toString(),
            '',
          ]);
        } else {
          url = _plantFieldMeasureUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldMeasureUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _rowMeasureUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldMeasureUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else {
      url = _fieldMeasureUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    }

    if (!url.endsWith("/")) {
      url = url + "/";
    }

    if (measureId != null) {
      url = url + measureId.toString() + "/";
    }

    // TODO LUCA CHECK: this (get and put in cache) goes directly into field cache, because post and put are only field specific
    dynamic observationList = await DigiAgriCache.getFieldData(url, fieldId);
    if (observationList == null) {
      observationList = await doGet(url, error: error);
      if (observationList != null) {
        await DigiAgriCache.putFieldData(url, fieldId, observationList);
      }
    }
    if ((error != null && error.isNotEmpty) || observationList == null) {
      return <Measure>[];
    }
    if (observationList is List) {
      return observationList.map((e) => Measure()..populateFromMap(e)).toList();
    } else {
      return [Measure()..populateFromMap(observationList)];
    }
  }

  Future<void> postMeasure(farmId, fieldId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldMeasureUrl
        .format([apiVersion, farmId.toString(), fieldId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertMeasure(dataMap);
    await doPost(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  Future<void> putMeasure(farmId, fieldId, measureId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _fieldMeasureUrl.format([
      apiVersion,
      farmId.toString(),
      fieldId.toString(),
      measureId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);

    await DigiAgriCache.clearFieldCache(fieldId);
  }

  /// Get the list of remote bands from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<RemoteBandData>> getRemoteBands(
      {sensorId, Map<String, dynamic>? error}) async {
    String url;
    url = _remoteBands.format([apiVersion, '']);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    if (sensorId != null) {
      url = url + sensorId.toString() + '/';
    }
    dynamic bandsList = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <RemoteBandData>[];
    }
    if (bandsList is List) {
      return bandsList
          .map((e) => RemoteBandData()..populateFromMap(e))
          .toList();
    } else {
      return [RemoteBandData()..populateFromMap(bandsList)];
    }
  }

  Future<List<RemoteSensor>> getRemoteSensors(
      {sensorId, Map<String, dynamic>? error}) async {
    String url;
    url = _farmRemoteSensors.format([apiVersion, '']);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    if (sensorId != null) {
      url = url + sensorId.toString() + '/';
    }
    dynamic bandsList = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <RemoteSensor>[];
    }
    if (bandsList is List) {
      return bandsList.map((e) => RemoteSensor()..populateFromMap(e)).toList();
    } else {
      return [RemoteSensor()..populateFromMap(bandsList)];
    }
  }

  Future<List<MeasureType>?> getMeasureTypes(
      {Map<String, dynamic>? error}) async {
    String url = _measureTypesUrl.format([apiVersion]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }

    dynamic measureTypes = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return null;
    }
    if (measureTypes is List) {
      return measureTypes
          .map((e) => MeasureType()..populateFromMap(e))
          .toList();
    }
    return [MeasureType()..populateFromMap(measureTypes)];
  }

  Future<List<Adversity>?> getAdversitys({Map<String, dynamic>? error}) async {
    String url = _adversitysUrl.format([apiVersion]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }

    dynamic adversitys = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return null;
    }
    if (adversitys is List) {
      return adversitys.map((e) => Adversity()..populateFromMap(e)).toList();
    }
    return [Adversity()..populateFromMap(adversitys)];
  }

  /// Get the list of machinaries for a field from the server.
  /// Add new machinery to the server
  /// Update an existing machinery
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<Machinery>> getMachinerys(farmId,
      {machineryId, Map<String, dynamic>? error}) async {
    String url;
    machineryId ??= "";
    url = _machineryUrl
        .format([apiVersion, farmId.toString(), machineryId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }

    dynamic bandsList = await doGet(url, error: error);
    if (error != null && error.isNotEmpty) {
      return <Machinery>[];
    }
    if (bandsList is List) {
      return bandsList.map((e) => Machinery()..populateFromMap(e)).toList();
    } else {
      return [Machinery()..populateFromMap(bandsList)];
    }
  }

  Future<void> postMachinery(farmId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _machineryUrl.format([apiVersion, farmId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertMachinery(dataMap);
    await doPost(url, dataMap, error: error);
  }

  Future<void> putMachinery(farmId, machineryId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _machineryUrl
        .format([apiVersion, farmId.toString(), machineryId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);
  }

  /// Get the list of experiments from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<Experiment>> getExperiments(farmId,
      {fieldId,
      subfieldId,
      rowId,
      plantId,
      experimentId,
      Map<String, dynamic>? error}) async {
    String url;
    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _plantSubfieldRowExperimentsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        } else {
          url = _plantFieldRowExperimentsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _plantSubfieldExperimentsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            '',
          ]);
        } else {
          url = _plantFieldExperimentsUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldExperimentsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _rowExperimentsUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldExperimentsUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else if (fieldId != null) {
      url = _fieldExperimentsUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    } else {
      url = _experimentsUrl.format([apiVersion, farmId.toString(), '']);
    }
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    if (experimentId != null) {
      url = url + experimentId.toString() + "/";
    }
    dynamic fieldsList = await doGet(url, error: error);
    if (fieldsList == null || (error != null && error.isNotEmpty)) {
      return <Experiment>[];
    }
    if (fieldsList is List) {
      return fieldsList.map((e) => Experiment()..populateFromMap(e)).toList();
    } else {
      return [Experiment()..populateFromMap(fieldsList)];
    }
  }

  Future<void> postExperiment(farmId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _experimentsUrl.format([apiVersion, farmId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertExperiment(dataMap);
    await doPost(url, dataMap, error: error);
  }

  Future<void> putExperiment(farmId, experimentId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _experimentsUrl
        .format([apiVersion, farmId.toString(), experimentId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);
  }

  /// Get the list of thesis associated to plants from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<ThesisPlant>> getThesisPlants(farmId,
      {fieldId,
      subfieldId,
      rowId,
      plantId,
      thesisplantId,
      Map<String, dynamic>? error}) async {
    String url;
    if (plantId != null) {
      if (rowId != null) {
        if (subfieldId != null) {
          url = _plantSubfieldRowThesisPlantUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        } else {
          url = _plantFieldRowThesisPlantUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            rowId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      } else {
        if (subfieldId != null) {
          url = _plantSubfieldThesisPlantUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            subfieldId.toString(),
            rowId.toString(),
            '',
          ]);
        } else {
          url = _plantFieldThesisPlantUrl.format([
            apiVersion,
            farmId.toString(),
            fieldId.toString(),
            plantId.toString(),
            ''
          ]);
        }
      }
    } else if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldThesisPlantUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          ''
        ]);
      } else {
        url = _rowThesisPlantUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          ''
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldThesisPlantUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        ''
      ]);
    } else if (fieldId != null) {
      url = _fieldThesisPlantUrl
          .format([apiVersion, farmId.toString(), fieldId.toString(), '']);
    } else {
      url = _thesisPlantUrl.format([apiVersion, farmId.toString(), '']);
    }
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    if (thesisplantId != null) {
      url = url + thesisplantId.toString() + "/";
    }
    dynamic fieldsList = await doGet(url, error: error);
    if (fieldsList == null || (error != null && error.isNotEmpty)) {
      return <ThesisPlant>[];
    }
    if (fieldsList is List) {
      return fieldsList.map((e) => ThesisPlant()..populateFromMap(e)).toList();
    } else {
      return [ThesisPlant()..populateFromMap(fieldsList)];
    }
  }

  Future<List<Thesis>> getThesisExperiment(farmId, experimentId,
      {thesisId, Map<String, dynamic>? error}) async {
    String url;
    url = _thesisexperimentUrl
        .format([apiVersion, farmId.toString(), experimentId.toString(), '']);
    if (thesisId != null) {
      url = url + thesisId.toString() + "/";
    }
    dynamic thesisList = await doGet(url, error: error);
    if (thesisList == null || (error != null && error.isNotEmpty)) {
      return <Thesis>[];
    }
    if (thesisList is List) {
      return thesisList.map((e) => Thesis()..populateFromMap(e)).toList();
    } else {
      return [Thesis()..populateFromMap(thesisList)];
    }
  }

  Future<void> postThesis(farmId, experimentId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _thesisexperimentUrl
        .format([apiVersion, farmId.toString(), experimentId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPost(url, dataMap, error: error);
  }

  Future<void> putThesis(farmId, experimentId, thesisId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _thesisPlantUrl.format([
      apiVersion,
      farmId.toString(),
      experimentId.toString(),
      thesisId.toString()
    ]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);
  }

  Future<List<ThesisPlant>> getThesisPlantExperiment(farmId, experimentId,
      {thesisPlantId, Map<String, dynamic>? error}) async {
    String url;
    url = _thesisplantexperimentUrl
        .format([apiVersion, farmId.toString(), experimentId.toString(), '']);
    if (thesisPlantId != null) {
      url = url + thesisPlantId.toString() + "/";
    }
    dynamic thesisList = await doGet(url, error: error);
    if (thesisList == null || (error != null && error.isNotEmpty)) {
      return <ThesisPlant>[];
    }
    if (thesisList is List) {
      return thesisList.map((e) => ThesisPlant()..populateFromMap(e)).toList();
    } else {
      return [ThesisPlant()..populateFromMap(thesisList)];
    }
  }

  Future<void> postThesisPlant(farmId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _thesisPlantUrl.format([apiVersion, farmId.toString(), ""]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    convertThesisPlant(dataMap);
    await doPost(url, dataMap, error: error);
  }

  Future<void> putThesisPlant(farmId, thesisPlantId, dataMap,
      {Map<String, dynamic>? error}) async {
    var url = _thesisPlantUrl
        .format([apiVersion, farmId.toString(), thesisPlantId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    await doPut(url, dataMap, error: error);
  }

  /// Get the list of poles associated to fields, subfields, rows from the server.
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<List<FieldPole>> getPoles(farmId,
      {fieldId, subfieldId, rowId, poleId, Map<String, dynamic>? error}) async {
    String url;
    if (rowId != null) {
      if (subfieldId != null) {
        url = _rowSubfieldPoleUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          subfieldId.toString(),
          rowId.toString(),
          '',
        ]);
      } else {
        url = _rowPoleUrl.format([
          apiVersion,
          farmId.toString(),
          fieldId.toString(),
          rowId.toString(),
          '',
        ]);
      }
    } else if (subfieldId != null) {
      url = _subfieldPoleUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        subfieldId.toString(),
        '',
      ]);
    } else if (fieldId != null) {
      url = _fieldPoleUrl.format([
        apiVersion,
        farmId.toString(),
        fieldId.toString(),
        '',
      ]);
    } else {
      url = _poleUrl.format([
        apiVersion,
        farmId.toString(),
        '',
      ]);
    }

    if (!url.endsWith("/")) {
      url = url + "/";
    }

    if (poleId != null) {
      url = url + poleId.toString() + "/";
    }
    dynamic poleList = await doGet(url, error: error);
    if (poleList == null || (error != null && error.isNotEmpty)) {
      return <FieldPole>[];
    }
    if (poleList is List) {
      return poleList.map((e) => FieldPole()..populateFromMap(e)).toList();
    } else {
      return [FieldPole()..populateFromMap(poleList)];
    }
  }

  Future<ThesisPlant> getThesisPlant(farmId, thesisPlantId,
      {Map<String, dynamic>? error}) async {
    String url = _thesisPlantUrl
        .format([apiVersion, farmId.toString(), thesisPlantId.toString()]);
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic thesisPlant = await doGet(url, error: error);
    if (thesisPlant == null || (error != null && error.isNotEmpty)) {
      return ThesisPlant();
    }
    if (thesisPlant is List) {
      return ThesisPlant()..populateFromMap(thesisPlant.first);
    } else {
      return ThesisPlant()..populateFromMap(thesisPlant);
    }
  }

  Future<String> getServerVersion({Map<String, dynamic>? error}) async {
    String url = _serverVersionUrl;
    if (!url.endsWith("/")) {
      url = url + "/";
    }
    dynamic version = await doGet(url, error: error);
    if (version == null || (error != null && error.isNotEmpty)) {
      return '';
    }
    return version['version'] ?? '';
  }
}

/// Utils class to perform GETs and POSTs and retrieve the auth token.
///
///
class ApiUtils {
  Map _map = {};
  bool httpURL = false;

  /// Set a configuration object.
  ///
  /// This is necessary to retrieve the token from the server. It contains authentication
  /// and server address:
  ///
  /// ```dart
  /// config = {
  ///   FemApi.FEMAPI_KEY_USERNAME: "test",
  ///   FemApi.FEMAPI_KEY_PASSWORD: "mypwd",
  ///   FemApi.FEMAPI_KEY_BASEURL: "https://serverurl/",
  /// };
  /// ```
  setConfiguration(map) {
    _map = map;
  }

  /// Perform a GET request for a given [url] and optional [parameters].
  ///
  /// If [error] contains something after the call, then something went wrong, and the
  /// key "error" can be used to get a message for the user.
  Future<dynamic> doGet(url,
      {Map<String, dynamic>? parameters, Map<String, dynamic>? error}) async {
    String? baseUrl = getBaseUrl();
    String token = await getToken();

    Uri uri;
    if (httpURL) {
      uri = urlHttp(baseUrl, url, parameters);
    } else {
      uri = urlHttps(baseUrl, url, parameters);
    }

    try {
      var headers = <String, String>{};
      headers.putIfAbsent('Accept', () => 'application/json');
      headers.putIfAbsent("Authorization", () => "TOKEN $token");

      http.Response response = await http.get(
        uri,
        headers: headers,
      );
      if (!isResponseCodeOk(response)) {
        if (error != null) {
          dynamic resp;
          try {
            resp = jsonDecode(response.body);
          } catch (e) {
            var msg = e.toString();
            if (msg.contains("doctype html")) {
              msg = "please contact your server administrator.";
            }
            resp = {"detail": msg};
          }
          error.putIfAbsent(
              "error",
              () =>
                  "An error occurred while getting data from the server: ${resp["detail"]}");
        }
        return null;
      }
      return jsonDecode(response.body);
    } catch (e) {
      if (error != null) {
        error.putIfAbsent(
            "error", () => "An error occurred while getting data from: $uri");
        // error.putIfAbsent("exception", () => e);
      }
      return null;
    }
  }

  bool isResponseCodeOk(http.Response response) =>
      response.statusCode == 200 || response.statusCode == 201;

  Future<dynamic> doDelete(url,
      {Map<String, dynamic>? parameters, Map<String, dynamic>? error}) async {
    String? baseUrl = getBaseUrl();
    String token = await getToken();

    Uri uri;
    if (httpURL) {
      uri = urlHttp(baseUrl, url, parameters);
    } else {
      uri = urlHttps(baseUrl, url, parameters);
    }

    try {
      var headers = <String, String>{};
      headers.putIfAbsent('Accept', () => 'application/json');
      headers.putIfAbsent("Authorization", () => "TOKEN $token");

      http.Response response = await http.delete(
        uri,
        headers: headers,
      );
      if (!isResponseCodeOk(response)) {
        if (error != null) {
          dynamic resp;
          try {
            resp = jsonDecode(response.body);
          } catch (e) {
            var msg = e.toString();
            if (msg.contains("doctype html")) {
              msg = "please contact your server administrator.";
            }
            resp = {"detail": msg};
          }
          error.putIfAbsent(
              "error",
              () =>
                  "An error occurred while getting data from the server: ${resp["detail"]}");
        }
      }
      return response;
    } catch (e) {
      if (error != null) {
        error.putIfAbsent(
            "error", () => "An error occurred while getting data from: $uri");
        // error.putIfAbsent("exception", () => e);
      }
      return null;
    }
  }

  /// Perform a POST request for a given [url] and optional [parameters].
  Future<dynamic> doPost(url, data,
      {Map<String, String>? parameters, Map<String, dynamic>? error}) async {
    String? baseUrl = getBaseUrl();
    String token = await getToken();

    Uri uri; // = Uri.parse(url);

    if (httpURL) {
      uri = urlHttp(baseUrl, url, parameters);
    } else {
      uri = urlHttps(baseUrl, url, parameters);
    }

    http.Response response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        "Authorization": "TOKEN $token",
      },
      body: jsonEncode(data),
    );

    if (isResponseCodeOk(response)) {
      return jsonDecode(response.body);
    } else {
      if (error != null) {
        error.putIfAbsent(
            "error",
            () =>
                "An error occurred while posting data to the server: ${response.body}");
      }
      return null;
    }
  }

  /// Perform a PUT request for a given [url] and optional [parameters].
  Future<dynamic> doPut(url, data,
      {Map<String, String>? parameters, Map<String, dynamic>? error}) async {
    String? baseUrl = getBaseUrl();
    String token = await getToken();

    Uri uri; // = Uri.parse(url);

    if (httpURL) {
      uri = urlHttp(baseUrl, url, parameters);
    } else {
      uri = urlHttps(baseUrl, url, parameters);
    }

    http.Response response = await http.put(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        "Authorization": "TOKEN $token",
      },
      body: jsonEncode(data),
    );

    if (isResponseCodeOk(response)) {
      return jsonDecode(response.body);
    } else {
      if (error != null) {
        error.putIfAbsent(
            "error",
            () =>
                "An error occurred while posting data to the server: ${response.body}");
      }
      return null;
    }
  }

  Future<String> getToken() async {
    String? token = _map[FemApi.FEMAPI_KEY_TOKEN];
    token ??= await TokenAuthentication().getToken();
    if (token == null) {
      throw StateError("Token could not be aquired from server.");
    }
    return token;
  }

  String? getBaseUrl() {
    String? baseUrl = _map[FemApi.FEMAPI_KEY_BASEURL];
    if (baseUrl != null) {
      if (baseUrl.startsWith("https://")) {
        baseUrl = baseUrl.substring(8);
      } else if (baseUrl.startsWith("http://")) {
        httpURL = true;
        baseUrl = baseUrl.substring(7);
      }
      if (baseUrl.endsWith("/")) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      }
    }
    return baseUrl;
  }
}

/// The token auth singleton object.
class TokenAuthentication {
  Map _configuration = {};

  static final TokenAuthentication _singleton = TokenAuthentication._internal();
  factory TokenAuthentication() => _singleton;

  TokenAuthentication._internal();

  /// Set a configuration object.
  ///
  /// This is necessary to retrieve the token from the server. It contains authentication
  /// and server address:
  ///
  ///```dart
  /// config = {
  ///   FemApi.FEMAPI_KEY_USERNAME: "test",
  ///   FemApi.FEMAPI_KEY_PASSWORD: "mypwd",
  ///   FemApi.FEMAPI_KEY_BASEURL: "https://serverurl/",
  /// };
  ///```
  setConfiguration(configuration) {
    _configuration = configuration;
  }

  /// Get a new token object from the server.
  Future<String?> getToken() async {
    String? username = _configuration[FemApi.FEMAPI_KEY_USERNAME];
    String? password = _configuration[FemApi.FEMAPI_KEY_PASSWORD];
    String? baseUrl = _configuration[FemApi.FEMAPI_KEY_BASEURL];
    if (username == null || password == null || baseUrl == null) {
      throw ArgumentError(
          "user, password and baseurl need to be set in the preferences.");
    }
    var map = {};
    map["username"] = username;
    map["password"] = password;

    if (!baseUrl.endsWith("/")) {
      baseUrl = baseUrl + "/";
    }
    var uri = Uri.parse(baseUrl + _tokenUrl);
    http.Response response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(map),
    );

    if (response.statusCode == 200) {
      var body = response.body;
      var tokenMap = jsonDecode(body);
      var token = tokenMap["token"];
      if (token == null) {
        token = tokenMap["key"];
      }
      _configuration[FemApi.FEMAPI_KEY_TOKEN] = token;
      await GpPreferences().setString('username', username);
      return token;
    } else {
      var body = response.body;
      if (body.toLowerCase().contains("html")) {
        throw StateError(body);
      }
      var bodyJson = jsonDecode(body);
      if (bodyJson.containsKey("non_field_errors")) {
        var errMsg = bodyJson["non_field_errors"].toString();
        if (errMsg.startsWith("[")) {
          errMsg = errMsg.substring(1, errMsg.length - 1);
        }
        throw StateError(errMsg);
      } else {
        throw StateError(
            "An error occurred while getting the token from the server (http ${response.statusCode}).");
      }
    }
  }
}
