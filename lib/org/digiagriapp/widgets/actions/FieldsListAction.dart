import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/FieldPage.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:smashlibs/smashlibs.dart';

class FieldsListAction extends AbstractToolbarAction {
  @override
  String getName(
    BuildContext context,
  ) {
    return FemFormNames.FIELDS;
  }

  String getFemTabName() {
    return FemFormNames.FIELDS;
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

        List<Widget> rows = projectSnap.data! as List<Widget>;

        return SingleChildScrollView(
          child: Column(
            children: rows,
          ),
        );
      },
      future: getFields(context, projectState, selectionState.farm.id),
    );
  }

  /// Get the fields data from the server for a given [farmId] and generate
  /// all widgets from these.
  Future<List<Widget>> getFields(
      BuildContext context, FemProjectState projectState, int farmId) async {
    var _screenWidth = ScreenUtilities.getWidth(context);
    var _isLargeScreen = ScreenUtilities.isLargeScreen(context);
    List<Widget> rows = [];
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return rows;
    }
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
    List<Field> fieldsList = await femApi.getFields(farmId);
    for (Field field in fieldsList) {
      Widget? imageWidget;
      if (field.imageB64.isEmpty) {
        imageWidget = Icon(
          MdiIcons.tractor,
          size: imagesWidth,
          color: FemColors.mainDecorations,
        );
      } else {
        imageWidget = Image.memory(
          base64Decode(field.imageB64),
          width: imagesWidth,
          height: imagesWidth,
        );
      }

      List<Widget> statsWidgets = [];
      for (MapEntry entry in field.statsMap.entries) {
        statsWidgets.add(SmashUI.normalText("${entry.key}: ${entry.value}"));
      }

      var row = Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: Container(
          decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
            width: 2,
            color: FemColors.mainDecorations,
          ))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              imageWidget,
              Expanded(
                flex: 3,
                child: ListTile(
                    contentPadding: const EdgeInsets.all(15),
                    title: SmashUI.titleText(field.name,
                        bold: true,
                        color: FemColors.mainDecorations,
                        textAlign: TextAlign.center),
                    subtitle: SizedBox(
                        child: GenericFormView(
                          FemFormNames.FIELDS_LIST,
                          field.id!,
                          doScaffold: false,
                        ),
                        height: 300)),
              ),
              if (_isLargeScreen && statsWidgets.isNotEmpty)
                Expanded(
                  flex: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(15),
                    title: SmashUI.titleText(
                        AppLocalizations.of(context)!.statistics,
                        bold: true,
                        color: FemColors.mainDecorations,
                        textAlign: TextAlign.center),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: statsWidgets,
                    ),
                  ),
                ),
              IconButton(
                  iconSize: imagesWidth / 2.0,
                  color: FemColors.mainDecorations,
                  onPressed: () async {
                    FemSelectionState selectionState =
                        Provider.of<FemSelectionState>(context, listen: false);
                    selectionState.onFieldSelection(field);
                    await Navigator.push(context,
                        MaterialPageRoute(builder: (context) => FieldPage()));
                    selectionState.onFieldSelectionSilently(null);
                  },
                  icon: Icon(MdiIcons.play))
            ],
          ),
        ),
      );
      rows.add(row);
    }
    return rows;
  }
}
