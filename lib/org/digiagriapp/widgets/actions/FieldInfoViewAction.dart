import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/PlantsOnMapViewer.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/SubfieldPage.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class FieldInfoViewAction extends AbstractToolbarAction {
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
            projectSnap.connectionState == ConnectionState.waiting ||
            projectSnap.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getFieldData(context, projectState, selectionState),
    );
  }

  Future<Widget> _getFieldData(BuildContext context,
      FemProjectState projectState, FemSelectionState selectionState) async {
    var _isLandscape = ScreenUtilities.isLandscape(context);

    var farm = selectionState.farm;
    var infield = selectionState.field!;

    var femApi = projectState.getFemApi();
    Map actives_number = {};
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<Field> fields = await femApi.getFields(farm.id, fieldId: infield.id);
    Field field = fields[0];
    List<Polygon> polygons = [];
    var geom = field.geom!;
    List<double> wsen = geom.bbox;
    List<List<List<List<double>>>> coordinates = geom.coordinates;
    List<List<List<double>>> polygonsList = coordinates[0];
    for (List<List<double>> polygonCoords in polygonsList) {
      var pointsList =
          polygonCoords.map((coords) => LatLng(coords[1], coords[0])).toList();
      final poly = Polygon(
        points: pointsList,
        borderColor: FemColors.mainDanger,
        borderStrokeWidth: 5,
      );
      polygons.add(poly);
    }

    Map<String, dynamic> errorMap = {};
    List<SubField> subfields =
        await femApi.getSubfield(farm.id, field.id, error: errorMap);
    List<Polygon> subfield_polygons = [];
    Map<String, List<List<List<double>>>> subfieldPolygonsMap = {};
    for (SubField subfield in subfields) {
      var subgeom = subfield.geom;
      var label = subfield.name;
      if (subgeom != null) {
        List<List<List<double>>> coordinates = subgeom.coordinates;
        List<List<double>> polygonsList = coordinates[0];
        subfieldPolygonsMap[subfield.id.toString()] = coordinates;
        var pointsList =
            polygonsList.map((coords) => LatLng(coords[1], coords[0])).toList();
        final poly = Polygon(
            points: pointsList,
            borderColor: FemColors.mainDangerDark,
            borderStrokeWidth: 2,
            label: label,
            labelStyle: TextStyle(
              color: Color.fromARGB(255, 50, 50, 50),
              backgroundColor: Color.fromARGB(255, 250, 250, 250),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ));
        subfield_polygons.add(poly);
      }
    }

    var backgroundMap = await FemMaps.getMapFromPreferences();
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    var fmap = CenterableMap();
    fmap.setInitParameters(
      maxZoom: 25,
      initBounds: JTS.Envelope.fromCoordinates(
          JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
      canRotate: mapRotation!,
    );
    fmap.addPostLayer(backgroundMap);
    fmap.addPostLayer(PolygonLayer(
      key: ValueKey("FEM_FIELDS_LAYER"),
      polygons: polygons,
    ));
    fmap.addPostLayer(PolygonLayer(
      key: ValueKey("FEM_SUBFIELDS_LAYER"),
      polygons: subfield_polygons,
    ));
    fmap.addPostLayer(GpsPositionLayer());

    bool? allRows =
        await GpPreferences().getBoolean(FemApi.APP_ALL_ROWS, false);

    if (allRows!) {
      Map<String, dynamic> errorMap = {};
      List<FieldRow> rows =
          await femApi.getRows(farm.id, field.id, error: errorMap);
      List<Polyline> polylines = [];

      for (FieldRow row in rows) {
        var rowgeom = row.geom;
        if (rowgeom != null) {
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
          polylines.add(line);
        }
      }
      fmap.addPostLayer(
          PolylineLayer(key: ValueKey("FEM_ROWS_LAYER"), polylines: polylines));
    }

    Widget map = Expanded(child: fmap);

    bool? allPlants =
        await GpPreferences().getBoolean(FemApi.APP_ALL_PLANTS, false);
    if (allPlants!) {
      map = PlantsOnMapViewer(
        fmap: fmap,
        femApi: femApi,
        farm: farm,
        field: field,
        allPlants: allPlants,
        showRowSelector: false,
      );
    }

    fmap.setTapHandlers(handleTap: (latLng, doublePoint) async {
      var tappedFieldIds = subfieldPolygonsMap.entries.where(
        (element) {
          if (element.value.any((element) => polygonContains(
              latLng, element.map((e) => LatLng(e[1], e[0])).toList()))) {
            return true;
          }
          return false;
        },
      );

      var tappedFields = subfields.where(
        (element) => tappedFieldIds.any((e) => e.key == element.id.toString()),
      );

      if (tappedFields.isNotEmpty) {
        FemSelectionState selectionState =
            Provider.of<FemSelectionState>(context, listen: false);
        selectionState.onSubFieldSelection(tappedFields.first);

        FormUrlItemsSetterHelper.setSubFieldSilently(
            context, tappedFields.first.id);
        await Navigator.push(
            context, MaterialPageRoute(builder: (context) => SubfieldPage()));
        selectionState.onSubFieldSelectionSilently(null);
        FormUrlItemsSetterHelper.removeSubFieldSilently(context);
      }
    });

    String fieldview = field.name;
    if (farm.short_code != null) {
      fieldview += " (${farm.short_code})";
    } else {
      fieldview += " (${farm.name})";
    }
    var infoList = [
      [
        AppLocalizations.of(context)!.fieldName,
        fieldview,
        MdiIcons.formatTitle
      ],
      ["ID", field.id, MdiIcons.identifier],
    ];
    for (MapEntry entry in field.activesMap.entries) {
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
      if (field.soilName != null)
        [AppLocalizations.of(context)!.soil, field.soilName, MdiIcons.terrain],
      if (field.managementName != null)
        [
          AppLocalizations.of(context)!.management,
          field.managementName,
          MdiIcons.compost
        ],
      [AppLocalizations.of(context)!.area, field.area, MdiIcons.vectorSquare],
      [
        AppLocalizations.of(context)!.position,
        "Lon: ${field.centroid!.coordinates[0].toStringAsFixed(7)}  Lat: ${field.centroid!.coordinates[1].toStringAsFixed(7)}",
        MdiIcons.crosshairsGps
      ],
    ];
    for (MapEntry entry in field.lastsMap.entries) {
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
    for (MapEntry entry in field.statsMap.entries) {
      if (entry.value != null && entry.value > 0) {
        String label = entry.key.replaceAll("_", " ");
        var icon = MdiIcons.information;
        if (entry.key.contains("plant")) {
          icon = MdiIcons.tree;
        } else if (entry.key.contains("row_length")) {
          icon = MdiIcons.vectorLine;
        } else if (entry.key.contains("row")) {
          icon = MdiIcons.landRowsHorizontal;
        } else if (entry.key.contains("subfield")) {
          icon = MdiIcons.landPlots;
        }
        infoList.add([label.toCapitalized(), entry.value, icon]);
      }
    }
    if (field.note != null && field.note != "")
      infoList.add([
        AppLocalizations.of(context)!.note,
        field.note,
        MdiIcons.information
      ]);

    var infoTiles = infoList
        .map((e) => actives_number.containsKey(e[0])
            ? ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString(),
                    nlines: actives_number[e[0]]),
                visualDensity: VisualDensity(horizontal: 0, vertical: 2),
              )
            : ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString()),
                visualDensity: VisualDensity(horizontal: 0, vertical: 2),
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
          getEditButton(context, field)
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
        getEditButton(context, field),
      ]);
    }
  }

  Align getEditButton(BuildContext context, Field field) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FloatingActionButton(
          tooltip: AppLocalizations.of(context)!.editField,
          onPressed: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericFormView(
                    FemFormNames.FIELDS,
                    field.id!,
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
