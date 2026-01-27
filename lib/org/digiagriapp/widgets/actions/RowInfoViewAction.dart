import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/PlantsOnMapViewer.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';

class RowInfoViewAction extends AbstractToolbarAction {
  @override
  String getName(
    BuildContext context,
  ) {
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
            projectSnap.connectionState == ConnectionState.waiting ||
            projectSnap.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getRowData(context, projectState, selectionState),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getRowData(BuildContext context, FemProjectState projectState,
      FemSelectionState selectionState) async {
    var _isLandscape = ScreenUtilities.isLandscape(context);

    var femApi = projectState.getFemApi();
    Map actives_number = {};
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    // widgets.add(Padding(
    //   padding: const EdgeInsets.all(15.0),
    //   child: FemUI.getTitle("Field: ${field.name} (${field.id})"),
    // ));

    var farm = selectionState.farm;
    var field = selectionState.field!;
    var subfield = selectionState.subfield;

    List<FieldRow> rows = await femApi.getRows(farm.id, field.id,
        subfieldId: subfield?.id, rowId: selectionState.row!.id);
    if (rows.length != 1 || rows[0].geom == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unabletoLoadData);
    }
    var row = rows[0];

    List<Polyline> rowsPolylines = [];

    var rowgeom = row.geom;
    List<double> wsen = rowgeom!.bbox;
    List<List<double>> rowcoords = rowgeom.coordinates;
    var pointsList =
        rowcoords.map((coords) => LatLng(coords[1], coords[0])).toList();
    final line = Polyline(
      points: pointsList,
      color: FemColors.mainWarning,
      strokeWidth: 2,
      borderColor: FemColors.grayBackground,
      borderStrokeWidth: 3,
    );
    rowsPolylines.add(line);

    var backgroundMap = await FemMaps.getMapFromPreferences();
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    bool? allPlants = true;
    //     await GpPreferences().getBoolean(FemApi.APP_SUBFIELD_PLANTS, false);

    var fmap = CenterableMap();
    fmap.setInitParameters(
      maxZoom: 25,
      initBounds: JTS.Envelope.fromCoordinates(
          JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
      canRotate: mapRotation!,
    );
    fmap.addPostLayer(backgroundMap);
    fmap.addPostLayer(PolylineLayer(
        key: ValueKey("FEM_ROWS_LAYER"), polylines: rowsPolylines));
    fmap.addPostLayer(GpsPositionLayer());

    Widget map = Expanded(child: fmap);
    bool? allInfo =
        await GpPreferences().getBoolean(FemApi.APP_ALL_INFO, false);
    if (allPlants!) {
      map = PlantsOnMapViewer(
        fmap: fmap,
        femApi: femApi,
        farm: farm,
        field: field,
        subfield: subfield,
        row: row,
        allPlants: allPlants,
        showRowSelector: false,
      );
    }

    var infoList = [];
    if (allInfo!) {
      String fieldview = field.name;
      if (farm.short_code != null) {
        fieldview += " (${farm.short_code})";
      } else {
        fieldview += " (${farm.name})";
      }
      infoList += [
        [
          AppLocalizations.of(context)!.fieldName,
          fieldview,
          MdiIcons.formatTitle
        ],
        if (subfield != null)
          {
            [
              AppLocalizations.of(context)!.subfieldName,
              subfield.name,
              MdiIcons.formatTitle
            ],
          }
      ];
    }
    infoList += [
      [AppLocalizations.of(context)!.rowName, row.name, MdiIcons.formatTitle],
      ["ID", row.id, MdiIcons.identifier],
    ];
    for (MapEntry entry in row.activesMap.entries) {
      if (!entry.key.contains("_id") &&
          entry.value != null &&
          entry.value.isNotEmpty) {
        String label = entry.key.replaceAll("_", " ");
        actives_number[label] = entry.value.length;
        var icon = MdiIcons.sprout;
        infoList.add([label.toCapitalized(), entry.value.join("\n"), icon]);
      }
    }
    infoList += [
      [AppLocalizations.of(context)!.length, row.length, MdiIcons.vectorLine],
    ];

    for (MapEntry entry in row.lastsMap.entries) {
      if (!entry.key.contains("_id")) {
        String label = entry.key.replaceAll("_", " ");
        var icon = MdiIcons.information;
        if (entry.key.contains("operation")) {
          icon = MdiIcons.cog;
        } else if (entry.key.contains("treatment")) {
          icon = MdiIcons.spray;
        } else if (entry.key.contains("irrigation")) {
          icon = MdiIcons.waterPump;
        } else if (entry.key.contains("observation")) {
          icon = MdiIcons.binoculars;
        } else if (entry.key.contains("measure")) {
          icon = MdiIcons.rulerSquareCompass;
        }
        infoList.add([label.toCapitalized(), entry.value, icon]);
      }
    }
    for (MapEntry entry in row.statsMap.entries) {
      if (entry.value != null && entry.value > 0) {
        String label = entry.key.replaceAll("_", " ");
        var icon = MdiIcons.information;
        if (entry.key.contains("plant")) {
          icon = MdiIcons.tree;
        } else if (entry.key.contains("row")) {
          icon = MdiIcons.landRowsHorizontal;
        } else if (entry.key.contains("subfield")) {
          icon = MdiIcons.landPlots;
        }
        infoList.add([label.toCapitalized(), entry.value, icon]);
      }
    }
    if (row.note != null && row.note != "")
      infoList.add(
          [AppLocalizations.of(context)!.note, row.note, MdiIcons.information]);
    var infoTiles = infoList
        .map((e) => actives_number.containsKey(e[0])
            ? ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString(),
                    nlines: actives_number[e[0]]),
              )
            : ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString()),
              ))
        .toList();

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
                    child: map,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: infoCard,
                ),
              ],
            ),
          ),
          getEditButton(context, row)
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
                  child: infoCard,
                ),
              ),
              Expanded(
                flex: 1,
                child: map,
              ),
            ],
          ),
        ),
        getEditButton(context, row),
      ]);
    }
  }

  Align getEditButton(BuildContext context, FieldRow row) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FloatingActionButton(
          tooltip: AppLocalizations.of(context)!.editRow,
          onPressed: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericFormView(
                    FemFormNames.ROWS,
                    row.id!,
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
