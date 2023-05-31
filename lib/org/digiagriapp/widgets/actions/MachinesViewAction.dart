import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:digiagriapp/org/digiagriapp/core/GenericListPage.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:smashlibs/smashlibs.dart';

class MachinesViewAction extends AbstractToolbarAction {
  @override
  String getName() {
    return FemFormNames.MACHINERYS;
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
      future: _getMachines(context, projectState, selectionState.farm.id),
    );

    // return Center(
    //     child:
    //         SmashUI.titleText("TODO", bold: true, textAlign: TextAlign.center));
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getMachines(
      BuildContext context, FemProjectState projectState, int farmId) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    // get all rows for the field
    List<Machinery> rows = await femApi.getMachinerys(farmId);
    if (rows.isNotEmpty) {
      //List<Widget> rowsList = [];
      List<Widget> rowsWidgets = [];
      for (Machinery row in rows) {
        var rowwid = GeneralListRow(row.id!, row.model ?? "", "Machinery");
        rowsWidgets.add(rowwid);
      }

      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: rowsWidgets,
        ),
      );
    } else {
      return Center(child: SmashUI.titleText("No data available."));
    }
  }
}
