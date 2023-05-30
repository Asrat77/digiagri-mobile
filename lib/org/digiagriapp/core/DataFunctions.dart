import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class DataFunctions {
  static final DATA_RETRIEVER_FUNCTION = {
    FemFormNames.PLANTS: getPlantsFunction,
    FemFormNames.ROWS: getRowsFunction,
    FemFormNames.MACHINERYS: getMachinerysFunction,
  };
  static final DATA_CREATOR_FUNCTION = {
    FemFormNames.PLANTS: createPlantFunction,
    FemFormNames.ROWS: createRowFunction,
    FemFormNames.MACHINERYS: createMachineryFunction,
  };
  static final DATA_UPLOAD_FUNCTION = {
    FemFormNames.PLANTS: uploadPlantFunction,
    FemFormNames.ROWS: uploadRowFunction,
    FemFormNames.MACHINERYS: uploadMachineryFunction,
  };

  static void setUrlSubstitutions(FemSelectionState selectionState) {
    FormsNetworkSupporter()
        .addUrlSubstitution("farm_pk", selectionState.farm.id.toString());
    if (selectionState.field != null) {
      FormsNetworkSupporter()
          .addUrlSubstitution("field_pk", selectionState.field!.id.toString());
    }
  }

// TODO implement upload functions
  static void uploadPlantFunction() {}

  static void uploadRowFunction() {}

  static void uploadMachineryFunction() {}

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

  static Future<dynamic> getRowsFunction(
      BuildContext context, int plantId) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    List<FieldRow> rows = await femApi.getFieldRows(
        selectionState.farm.id, selectionState.field!.id,
        rowId: plantId);
    if (rows.length != 1) {
      return SmashUI.errorWidget("Unable to retrieve plant of id ${plantId}");
    }

    setUrlSubstitutions(selectionState);
    var plantsMap = rows[0].toMap();
    return plantsMap;
  }

  static Future<dynamic> getPlantsFunction(
      BuildContext context, int plantId) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    List<FieldPlant> plants = await femApi.getFieldPlants(
        selectionState.farm.id, selectionState.field!.id,
        plantId: plantId);
    if (plants.length != 1) {
      return SmashUI.errorWidget("Unable to retrieve plant of id ${plantId}");
    }

    setUrlSubstitutions(selectionState);
    var plantsMap = plants[0].toMap();
    return plantsMap;
  }

  static Future<dynamic> getMachinerysFunction(
      BuildContext context, int machineryId) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    List<Machinery> machinerys = await femApi
        .getMachinerys(selectionState.farm.id, machineryId: machineryId);
    if (machinerys.length != 1) {
      return SmashUI.errorWidget(
          "Unable to retrieve plant of id ${machineryId}");
    }

    setUrlSubstitutions(selectionState);
    var plantsMap = machinerys[0].toMap();
    return plantsMap;
  }
}
