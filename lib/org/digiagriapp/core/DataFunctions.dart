import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/Forms.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class DataFunctions {
  static final DATA_RETRIEVER_FUNCTION = {
    FemFormNames.PLANTS: getPlantsFunction
  };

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

    FormsNetworkSupporter()
        .addUrlSubstitution("farm_pk", selectionState.farm.id.toString());
    FormsNetworkSupporter()
        .addUrlSubstitution("field_pk", selectionState.field!.id.toString());
    var plantsMap = plants[0].toMap();
    return plantsMap;
  }
}
