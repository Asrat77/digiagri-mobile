import 'dart:math';

import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/SubfieldPage.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class ExperimentInfoViewAction extends AbstractToolbarAction {
  @override
  String getName(BuildContext context) {
    return AppLocalizations.of(context)!.info;
  }

  String getFemTabName() {
    return "Info";
  }

  @override
  bool canAddNew() {
    return false;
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
      future: _getExperimentData(context, projectState, selectionState),
    );
  }

  /// Get the data from the server for a given [farmId] and [Experiment] and generate
  /// all widgets from these.
  Future<Widget> _getExperimentData(BuildContext context,
      FemProjectState projectState, FemSelectionState selectionState) async {
    var _isLandscape = ScreenUtilities.isLandscape(context);

    var farm = selectionState.farm;
    var experiment = selectionState.experiment!;

    var femApi = projectState.getFemApi();
    int n_thesis = 1;
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    // widgets.add(Padding(
    //   padding: const EdgeInsets.all(15.0),
    //   child: FemUI.getTitle("Field: ${field.name} (${field.id})"),
    // ));
    // List<Experiment> experiments =
    //     await femApi.getExperiments(farm.id, fieldId: inexperiment.id);
    // Experiment experiment = experiments[0];

    var infoList = [];
    for (MapEntry entry in experiment.statsMap.entries) {
      String label = entry.key.replaceAll("_", " ");
      var value;
      var icon;
      if (entry.key == "thesis") {
        label = "Plant count per thesis";
        n_thesis = entry.value.length;
        value = entry.value.join("\n").replaceAll("{", "").replaceAll("}", "");
        icon = MdiIcons.group;
      } else if (entry.key == "plant_harvest_missing") {
        n_thesis = entry.value.length;
        value = entry.value.join("\n").replaceAll("{", "").replaceAll("}", "");
      } else {
        value = entry.value;
      }
      if (entry.key.toString().startsWith('plant')) {
        icon = MdiIcons.tree;
      }
      if (entry.key == "plant_harvest_missing" && entry.value.length == 0) {
        continue;
      } else {
        infoList.add([label.toCapitalized(), value, icon]);
      }
    }

    List special_list = ["Thesis", "Plant harvest missing"];

    var infoTiles = infoList
        .map((e) => special_list.contains(e[0])
            ? ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle:
                    FemUI.getListTileText(e[1].toString(), nlines: n_thesis),
              )
            : ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString()),
              ))
        .toList();
    // if (material != null) {
    //   infoTiles.add(material);
    // }
    // if (irrigation != null) {
    //   infoTiles.add(irrigation);
    // }

    var infoCard = Container(
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: ListView(
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        children: infoTiles,
      ),
    );

    if (_isLandscape) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Stack(children: [
          Center(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 5.0),
                    child: GenericFormView(
                      FemFormNames.EXPERIMENT,
                      experiment.id!,
                      doScaffold: false,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: infoCard,
                ),
              ],
            ),
          ),
          getEditButton(context, experiment)
        ]),
      );
    } else {
      return Stack(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child:
                      GenericFormView(FemFormNames.EXPERIMENT, experiment.id!),
                ),
              ),
              Expanded(
                flex: 1,
                child: infoCard,
              ),
            ],
          ),
        ),
        getEditButton(context, experiment),
      ]);
    }
  }

  Align getEditButton(BuildContext context, Experiment experiment) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FloatingActionButton(
          tooltip: AppLocalizations.of(context)!.editExperiment,
          onPressed: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericFormView(
                    FemFormNames.EXPERIMENT,
                    experiment.id!,
                    canEdit: true,
                    editMode: true,
                  ),
                ));
            GenericReloader provider =
                Provider.of<GenericReloader>(context, listen: false);
            provider.reload();
          },
          child: Icon(
            MdiIcons.pencil,
            color: FemColors.mainBackground,
            size: 36,
          ),
        ),
      ),
    );
  }
}
