import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/irrigations_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FieldIrrigationsViewAction extends AbstractToolbarAction {
  @override
  String getName(
    BuildContext context,
  ) {
    return AppLocalizations.of(context)!.irrigations;
  }

  String getFemTabName() {
    return "Irrigations";
  }

  @override
  bool canAddNew() {
    return true;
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
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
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
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    Map<String, dynamic> errorMap = {};
    var irriList =
        await femApi.getIrrigations(farmId, field.id, error: errorMap);

    if (irriList.isNotEmpty) {
      List<Widget> irriWidgets = [];
      for (IrrigationData irri in irriList) {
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
      return Center(
          child:
              SmashUI.titleText(AppLocalizations.of(context)!.noDataAvailable));
    }
  }
}
