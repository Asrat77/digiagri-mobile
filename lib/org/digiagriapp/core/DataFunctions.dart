import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DataFunctions {
  static final DATA_RETRIEVER_FUNCTION = {
    FemFormNames.FARMS: getFarmsFunction,
    FemFormNames.PLANTS: getPlantsFunction,
    FemFormNames.ROWS: getRowsFunction,
    FemFormNames.MACHINERYS: getMachinerysFunction,
    FemFormNames.FIELDS: getFieldsFunction,
    FemFormNames.SUBFIELD: getSubfieldsFunction,
    FemFormNames.FIELDS_LIST: getFieldsFunction,
    FemFormNames.ROWS_LIST: getRowsFunction,
    FemFormNames.PLANTS_LIST: getPlantsFunction,
    FemFormNames.SUBFIELD_LIST: getSubfieldsFunction,
    FemFormNames.MATERIAL: getMaterialsFunction,
    FemFormNames.OPERATION: getOperationsFunction,
    FemFormNames.TREATMENT: getTreatmentsFunction,
    FemFormNames.IRRIGATION: getIrrigationFunction,
    FemFormNames.EXPERIMENT: getExperimentFunction,
    FemFormNames.OBSERVATION: getObservationsFunction,
    FemFormNames.MEASURE: getMeasuresFunction,
    FemFormNames.THESISPLANT: getThesisPlantFunction,
  };
  static final DATA_CREATOR_FUNCTION = {
    FemFormNames.FARMS: createFarmFunction,
    FemFormNames.PLANTS: createPlantFunction,
    FemFormNames.ROWS: createRowFunction,
    FemFormNames.MACHINERYS: createMachineryFunction,
    FemFormNames.FIELDS: createFieldFunction,
    FemFormNames.SUBFIELD: createSubfieldFunction,
    FemFormNames.MATERIAL: createMaterialFunction,
    FemFormNames.OPERATION: createOperationFunction,
    FemFormNames.TREATMENT: createTreatmentFunction,
    FemFormNames.IRRIGATION: createIrrigationtFunction,
    FemFormNames.EXPERIMENT: createExperimentFunction,
    FemFormNames.OBSERVATION: createObservationFunction,
    FemFormNames.MEASURE: createMeasureFunction,
    FemFormNames.THESISPLANT: createThesisPlantFunction,
  };
  static final DATA_UPLOAD_FUNCTION = {
    FemFormNames.FARMS: uploadFarmFunction,
    FemFormNames.PLANTS: uploadPlantFunction,
    FemFormNames.ROWS: uploadRowFunction,
    FemFormNames.MACHINERYS: uploadMachineryFunction,
    FemFormNames.FIELDS: uploadFieldFunction,
    FemFormNames.SUBFIELD: uploadSubfieldFunction,
    FemFormNames.MATERIAL: uploadMaterialFunction,
    FemFormNames.OPERATION: uploadOperationFunction,
    FemFormNames.TREATMENT: uploadTreatmentFunction,
    FemFormNames.IRRIGATION: uploadIrrigationFunction,
    FemFormNames.EXPERIMENT: uploadExperimentFunction,
    FemFormNames.OBSERVATION: uploadObservationFunction,
    FemFormNames.MEASURE: uploadMeasureFunction,
    FemFormNames.THESISPLANT: uploadThesisPlantFunction,
  };

  static void setUrlSubstitutions(
      BuildContext context, FemSelectionState selectionState) {
    FormUrlItemsState formUrlItemsState =
        Provider.of<FormUrlItemsState>(context, listen: false);

    //! TODO check if these need to be triggered NOT silently
    formUrlItemsState.setFormUrlItemSilently(
        "farm_pk", selectionState.farm.id.toString());
    if (selectionState.field != null) {
      formUrlItemsState.setFormUrlItemSilently(
          "field_pk", selectionState.field!.id.toString());
    }
  }

  static void checkNull(Map<String, dynamic> dataMap, dynamic field) {
    List<String> fieldList;
    if (field is List) {
      fieldList = field.map((e) => e.toString()).toList();
    } else {
      fieldList = [field.toString()];
    }
    for (var field in fieldList) {
      var data = dataMap[field];
      if (data != null) {
        if (data is int && data == -1) {
          dataMap[field] = null;
        }
        if (data is String && data == "") {
          dataMap[field] = null;
        }
      }
    }
  }

  static void convertToIntList(Map<String, dynamic> dataMap, String field) {
    var data = dataMap[field];
    if (data != null) {
      if (data is String) {
        List<int> intList;
        if (data.isEmpty) {
          intList = [];
        } else {
          intList = data.split(";").map((e) => int.parse(e)).toList();
          intList.removeWhere((e) => e == -1);
        }
        dataMap[field] = intList;
      } else if (data is int && data == -1) {
        dataMap[field] = [];
      }
    } else {
      dataMap[field] = [];
    }
  }

// TODO implement upload functions
  static Future<String?> uploadPlantFunction(
      BuildContext context, int plantId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, "row");
    checkNull(dataMap, "subfield");
    checkNull(dataMap, "position");
    checkNull(dataMap, "block");
    checkNull(dataMap, "tag");

    Map<String, dynamic> errorMap = {};
    if (plantId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMap.remove('id');
      await femApi.postPlant(
          selectionState.farm.id, selectionState.field!.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putPlant(
          selectionState.farm.id, selectionState.field!.id, plantId, dataMap,
          error: errorMap);
    }

    if (errorMap.isNotEmpty) {
      return errorMap['detail'] ??
          AppLocalizations.of(context)!.plantUploadError;
    }

    return null;
  }

  static Future<String?> uploadRowFunction(
      BuildContext context, int rowId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }
    checkNull(dataMap, "subfield");

    Map<String, dynamic> errorMap = {};
    if (rowId == -1) {
      // a new row is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postRow(
          selectionState.farm.id, selectionState.field!.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putRow(
          selectionState.farm.id, selectionState.field!.id, rowId, dataMap,
          subfieldId: selectionState.subfield?.id, error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ?? AppLocalizations.of(context)!.rowUploadError;
    }

    return null;
  }

  static Future<String?> uploadMachineryFunction(BuildContext context,
      int machineryId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, ["capacity", "uid", "year"]);

    Map<String, dynamic> errorMap = {};
    if (machineryId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postMachinery(selectionState.farm.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putMachinery(selectionState.farm.id, machineryId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.machineryUploadError;
    }

    return null;
  }

  static Future<String?> uploadOperationFunction(BuildContext context,
      int operationId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, ["date", "machinery", "typee"]);

    convertToIntList(dataMap, "field");
    convertToIntList(dataMap, "subfield");
    convertToIntList(dataMap, "row");
    convertToIntList(dataMap, "plant");

    Map<String, dynamic> errorMap = {};
    if (operationId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postOperation(
          selectionState.farm.id, selectionState.field?.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putOperation(selectionState.farm.id,
          selectionState.field?.id, operationId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.operationUploadError;
    }

    return null;
  }

  static Future<String?> uploadTreatmentFunction(BuildContext context,
      int treatmentId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, [
      "mixture",
      "adversity",
      "machinery",
      "typee",
      "note",
      "field",
      "subfield",
      "row",
      "plant"
    ]);
    convertToIntList(dataMap, "field");
    convertToIntList(dataMap, "subfield");
    convertToIntList(dataMap, "row");
    convertToIntList(dataMap, "plant");
    convertToIntList(dataMap, "products");

    Map<String, dynamic> errorMap = {};
    if (treatmentId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postTreatment(
          selectionState.farm.id, selectionState.field?.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putTreatment(selectionState.farm.id,
          selectionState.field?.id, treatmentId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.treatmentUploadError;
    }

    return null;
  }

  static Future<String?> uploadIrrigationFunction(BuildContext context,
      int treatmentId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    Map<String, dynamic> dataMapToSend = Map.from(dataMap);

    checkNull(dataMapToSend, "unit");
    checkNull(dataMapToSend, "value");

    convertToIntList(dataMapToSend, "field");
    convertToIntList(dataMapToSend, "subfield");
    convertToIntList(dataMapToSend, "row");
    convertToIntList(dataMapToSend, "openings");

    Map<String, dynamic> errorMap = {};
    if (treatmentId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMapToSend.remove('id');

      await femApi.postIrrigation(
          selectionState.farm.id, selectionState.field?.id, dataMapToSend,
          error: errorMap);
    } else {
      await femApi.putIrrigation(selectionState.farm.id,
          selectionState.field?.id, treatmentId, dataMapToSend,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.irrigationUploadError;
    }

    return null;
  }

  static Future<String?> uploadMaterialFunction(BuildContext context,
      int materialId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, [
      "spacing",
      "system",
      "form",
      "status",
      "clone",
      "rootstock",
      "end",
      "rootstock_clone",
      "nursery",
      "creation_type",
      "supplier"
    ]);
    convertToIntList(dataMap, "field");
    convertToIntList(dataMap, "subfield");
    convertToIntList(dataMap, "row");
    convertToIntList(dataMap, "plant");

    Map<String, dynamic> errorMap = {};
    if (materialId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postMaterial(
          selectionState.farm.id, selectionState.field?.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putMaterial(
          selectionState.farm.id, selectionState.field?.id, materialId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.materialUploadError;
    }

    return null;
  }

  static Future<String?> uploadFieldFunction(
      BuildContext context, int fieldId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, "soil");
    checkNull(dataMap, "management");
    checkNull(dataMap, "start_date");
    checkNull(dataMap, "end_date");

    Map<String, dynamic> errorMap = {};
    if (fieldId == -1) {
      // a new field is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postField(selectionState.farm.id, dataMap, error: errorMap);
    } else {
      await femApi.putField(selectionState.farm.id, fieldId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.fieldUploadError;
    }

    return null;
  }

  static Future<String?> uploadFarmFunction(
      BuildContext context, int farmId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, "municipality");
    checkNull(dataMap, "users");

    Map<String, dynamic> errorMap = {};
    if (farmId == -1) {
      // a new field is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postFarm(dataMap, error: errorMap);
    } else {
      await femApi.putFarm(farmId, dataMap, error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.fieldUploadError;
    }

    return null;
  }

  static Future<String?> uploadSubfieldFunction(BuildContext context,
      int subFieldId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, "management");
    checkNull(dataMap, "start_date");
    checkNull(dataMap, "end_date");

    Map<String, dynamic> errorMap = {};
    if (subFieldId == -1) {
      // a new subfield is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postSubfield(
          selectionState.farm.id, selectionState.field!.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putSubfield(
          selectionState.farm.id, selectionState.field!.id, subFieldId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.subfieldUploadError;
    }

    return null;
  }

  static Future<String?> uploadExperimentFunction(BuildContext context,
      int experimentId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, "year_type");
    convertToIntList(dataMap, "typee");
    convertToIntList(dataMap, "user");
    convertToIntList(dataMap, "thesis");
    convertToIntList(dataMap, "farm");

    Map<String, dynamic> errorMap = {};
    if (experimentId == -1) {
      // a new field is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postExperiment(selectionState.farm.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putExperiment(selectionState.farm.id, experimentId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.fieldUploadError;
    }

    return null;
  }

  static Future<String?> uploadThesisPlantFunction(BuildContext context,
      int thesisPlantId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, "block");
    checkNull(dataMap, "start_date");
    checkNull(dataMap, "end_date");
    convertToIntList(dataMap, "plant");
    convertToIntList(dataMap, "experiment");
    convertToIntList(dataMap, "thesis");

    Map<String, dynamic> errorMap = {};
    if (thesisPlantId == -1) {
      // a new field is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postTheoryPlant(selectionState.farm.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putTheoryPlant(
          selectionState.farm.id, thesisPlantId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.fieldUploadError;
    }

    return null;
  }

  static Future<String?> uploadObservationFunction(BuildContext context,
      int observationId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, ["time", "note"]);

    convertToIntList(dataMap, "observer");
    convertToIntList(dataMap, "adversity");
    convertToIntList(dataMap, "status");
    convertToIntList(dataMap, "field");
    convertToIntList(dataMap, "subfield");
    convertToIntList(dataMap, "row");
    convertToIntList(dataMap, "plant");

    Map<String, dynamic> errorMap = {};
    if (observationId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postObservation(
          selectionState.farm.id, selectionState.field?.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putObservation(selectionState.farm.id,
          selectionState.field?.id, observationId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.observationUploadError;
    }

    return null;
  }

  static Future<String?> uploadMeasureFunction(
      BuildContext context, int measureId, Map<String, dynamic> dataMap) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return AppLocalizations.of(context)!.unableToConnectToTheServer;
    }

    checkNull(dataMap, ["time", "note", "value", "integrity"]);

    convertToIntList(dataMap, "observer");
    convertToIntList(dataMap, "valuetype");
    convertToIntList(dataMap, "field");
    convertToIntList(dataMap, "subfield");
    convertToIntList(dataMap, "row");
    convertToIntList(dataMap, "plant");

    Map<String, dynamic> errorMap = {};
    if (measureId == -1) {
      // a new plant is uploaded, remove the id, it will be server generated
      dataMap.remove('id');

      await femApi.postMeasure(
          selectionState.farm.id, selectionState.field?.id, dataMap,
          error: errorMap);
    } else {
      await femApi.putMeasure(
          selectionState.farm.id, selectionState.field?.id, measureId, dataMap,
          error: errorMap);
    }
    if (errorMap.isNotEmpty) {
      return errorMap['error'] ??
          AppLocalizations.of(context)!.measureUploadError;
    }

    return null;
  }

  static dynamic createPlantFunction() {
    FieldPlant fplant = FieldPlant();
    return fplant.toMap();
  }

  static dynamic createRowFunction() {
    FieldRow frow = FieldRow();
    return frow.toMap();
  }

  static dynamic createMachineryFunction() {
    Machinery fmachinery = Machinery();
    return fmachinery.toMap();
  }

  static dynamic createMaterialFunction() {
    MaterialData fmaterial = MaterialData();
    return fmaterial.toMap();
  }

  static dynamic createFieldFunction() {
    Field ffield = Field();
    return ffield.toMap();
  }

  static dynamic createFarmFunction() {
    Farm ffarm = Farm();
    return ffarm.toMap();
  }

  static dynamic createSubfieldFunction() {
    SubField sfield = SubField();
    return sfield.toMap();
  }

  static dynamic createOperationFunction() {
    Operation ope = Operation();
    return ope.toMap();
  }

  static dynamic createTreatmentFunction() {
    Treatment treat = Treatment();
    return treat.toMap();
  }

  static dynamic createIrrigationtFunction() {
    IrrigationData irri = IrrigationData();
    return irri.toMap();
  }

  static dynamic createExperimentFunction() {
    Experiment evi = Experiment();
    return evi.toMap();
  }

  static dynamic createThesisPlantFunction() {
    ThesisPlant tp = ThesisPlant();
    return tp.toMap();
  }

  static dynamic createObservationFunction() {
    Observation obs = Observation();
    return obs.toMap();
  }

  static dynamic createMeasureFunction() {
    Measure mea = Measure();
    return mea.toMap();
  }

  /// Get rows. If a single is asked, a [SerializableObj] is returned,
  /// else, a list of it.
  static Future<dynamic> getRowsFunction(BuildContext context,
      [int? rowId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    if (rowId == null) {
      rowId = selectionState.row?.id;
    }

    List<FieldRow> rows = await femApi.getRows(
      selectionState.farm.id,
      selectionState.field!.id,
      subfieldId: selectionState.subfield?.id,
      rowId: rowId,
    );
    if (rowId != null && rows.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveRowOfId} ${rowId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (rowId != null) {
      return rows[0];
    } else {
      return rows;
    }
  }

  static Future<dynamic> getPlantsFunction(BuildContext context,
      [int? plantId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<FieldPlant> plants = await femApi.getPlants(
        selectionState.farm.id, selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: plantId);
    if (plantId != null && plants.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrievePlantOfId} ${plantId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (plantId != null) {
      return plants[0];
    } else {
      return plants;
    }
  }

  /// Get machineries. If a single is asked, a [SerializableObj] is returned,
  /// else, a list of it.
  static Future<dynamic> getMachinerysFunction(BuildContext context,
      [int? machineryId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Machinery> machinerys = await femApi
        .getMachinerys(selectionState.farm.id, machineryId: machineryId);
    if (machineryId != null && machinerys.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveMachineryOfId} ${machineryId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (machineryId != null) {
      return machinerys[0];
    } else {
      return machinerys;
    }
  }

  static Future<dynamic> getOperationsFunction(BuildContext context,
      [int? operationId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Operation> operations = await femApi.getOperation(
        selectionState.farm.id, selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        operationId: operationId);
    if (operationId != null && operations.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveOperationOfId} ${operationId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (operationId != null) {
      return operations[0];
    } else {
      return operations;
    }
  }

  static Future<dynamic> getTreatmentsFunction(BuildContext context,
      [int? treatmentId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Treatment> treatments = await femApi.getTreatment(
        selectionState.farm.id, selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        treatmentId: treatmentId);
    if (treatmentId != null && treatments.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveTreatmentOfId} ${treatmentId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (treatmentId != null) {
      return treatments[0];
    } else {
      return treatments;
    }
  }

  static Future<dynamic> getMaterialsFunction(BuildContext context,
      [int? materialId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<MaterialData> materials = await femApi.getMaterials(
        selectionState.farm.id, selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        materialId: materialId);
    if (materialId != null && materials.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveMaterialOfId} ${materialId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (materialId != null) {
      return materials[0];
    } else {
      return materials;
    }
  }

  static Future<dynamic> getIrrigationFunction(BuildContext context,
      [int? irrigationId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<IrrigationData> irrigations = await femApi.getIrrigations(
        selectionState.farm.id, selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        irrigationId: irrigationId);
    if (irrigationId != null && irrigations.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveIrrigationOfId} ${irrigationId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (irrigationId != null) {
      return irrigations[0];
    } else {
      return irrigations;
    }
  }

  static Future<dynamic> getFieldsFunction(BuildContext context,
      [int? fieldId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Field> fields =
        await femApi.getFields(selectionState.farm.id, fieldId: fieldId);

    if (fieldId != null && fields.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveFieldOfId} ${fieldId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (fieldId != null) {
      return fields[0];
    } else {
      return fields;
    }
  }

  static Future<dynamic> getFarmsFunction(BuildContext context,
      [int? farmId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Farm> farms = await femApi.getFarms(farmId: farmId);

    if (farmId != null && farms.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveFieldOfId} ${farmId}");
    }

    if (farmId != null) {
      return farms[0];
    } else {
      return farms;
    }
  }

  static Future<dynamic> getSubfieldsFunction(BuildContext context,
      [int? subfieldId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<SubField> subfields = await femApi.getSubfield(
        selectionState.farm.id, selectionState.field!.id,
        subfieldId: subfieldId);
    if (subfieldId != null && subfields.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveSubfieldOfId} ${subfieldId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (subfieldId != null) {
      return subfields[0];
    } else {
      return subfields;
    }
  }

  static Future<dynamic> getExperimentFunction(BuildContext context,
      [int? experimentId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Experiment> experiments = await femApi.getExperiments(
        selectionState.farm.id,
        fieldId: selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        experimentId: experimentId);
    if (experimentId != null && experiments.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveEvidenceOfId} ${experimentId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (experimentId != null) {
      return experiments[0];
    } else {
      return experiments;
    }
  }

  static Future<dynamic> getObservationsFunction(BuildContext context,
      [int? observationId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Observation> observation = await femApi.getObservation(
        selectionState.farm.id, selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        observationId: observationId);
    if (observationId != null && observation.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveObservationOfId} ${observationId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (observationId != null) {
      return observation[0];
    } else {
      return observation;
    }
  }

  static Future<dynamic> getMeasuresFunction(BuildContext context,
      [int? measureId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Measure> measures = await femApi.getMeasure(
        selectionState.farm.id, selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        measureId: measureId);
    if (measureId != null && measures.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveMeasureOfId} ${measureId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (measureId != null) {
      return measures[0];
    } else {
      return measures;
    }
  }

  static Future<dynamic> getThesisPlantFunction(BuildContext context,
      [int? thesisPlantId]) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<ThesisPlant> thesisplant = await femApi.getThesisPlants(
        selectionState.farm.id,
        fieldId: selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        thesisplantId: thesisPlantId);
    if (thesisPlantId != null && thesisplant.length != 1) {
      return SmashUI.errorWidget(
          "${AppLocalizations.of(context)!.unableToRetrieveObservationOfId} ${thesisPlantId}");
    }

    setUrlSubstitutions(context, selectionState);
    if (thesisPlantId != null) {
      return thesisplant[0];
    } else {
      return thesisplant;
    }
  }
}
