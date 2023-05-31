import 'package:cached_network_image/cached_network_image.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:digiagriapp/org/digiagriapp/api/api_connection.dart';
import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/chart_widget.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/designs/DesignDataPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/designs/DesignWidgetState.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/FieldPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/ImageUploadButton.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/irrigationdata_widgets.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/irrigations_widget.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/PlantPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/RowsListPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:smashlibs/smashlibs.dart';
import 'package:swipe_image_gallery/swipe_image_gallery.dart';

class FieldIrrigationsViewAction extends AbstractToolbarAction {
  @override
  String getName() {
    return "Irrigations";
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
      future: _getIrrigations(
          context, projectState, selectionState.farm.id, selectionState.field!),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getIrrigations(BuildContext context,
      FemProjectState projectState, int farmId, Field field) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    Map<String, dynamic> errorMap = {};
    var irriList =
        await femApi.getIrrigations(farmId, field.id, error: errorMap);

    if (irriList.isNotEmpty) {
      List<Widget> irriWidgets = [];
      for (IrrigationData irri in irriList!) {
        var irriwid = IrrigationWidget(farmId, field, irri);
        irriWidgets.add(irriwid);
      }

      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: irriWidgets,
        ),
      );
    } else {
      return Center(child: SmashUI.titleText("No data available."));
    }
  }
}
