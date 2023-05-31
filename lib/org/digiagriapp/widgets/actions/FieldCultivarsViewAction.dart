import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/designs/DesignWidgetState.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class FieldCultivarsViewAction extends AbstractToolbarAction {
  @override
  String getName() {
    return "Cultivars";
  }

  @override
  Widget getViewWidget(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.data == null) {
          return SmashCircularProgress(label: "Loading data...");
        }

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getCultivars(
          context, projectState, selectionState.farm.id, selectionState.field!),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getCultivars(BuildContext context,
      FemProjectState projectState, int farmId, Field field) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    var designList = await femApi.getDesigns(farmId, field.id);

    if (designList.isNotEmpty) {
      List<Widget> designWidgets = [];
      for (var design in designList!) {
        var designCont = DesignWidget(farmId, field, design);
        designWidgets.add(designCont);
      }

      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: designWidgets,
        ),
      );
    } else {
      return Center(child: SmashUI.titleText("No data available."));
    }
  }
}
