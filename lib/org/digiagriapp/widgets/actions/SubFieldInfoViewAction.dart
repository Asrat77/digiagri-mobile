import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class SubFieldInfoViewAction extends AbstractToolbarAction {
  @override
  String getName() {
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
          return SmashCircularProgress(label: "Loading data...");
        }

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getSubFieldData(context, projectState, selectionState),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getSubFieldData(BuildContext context,
      FemProjectState projectState, FemSelectionState selectionState) async {
    var _isLandscape = ScreenUtilities.isLandscape(context);
    var _isLargeScreen = ScreenUtilities.isLargeScreen(context);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    // widgets.add(Padding(
    //   padding: const EdgeInsets.all(15.0),
    //   child: FemUI.getTitle("Field: ${field.name} (${field.id})"),
    // ));

    var farm = selectionState.farm;
    var field = selectionState.field!;

    List<SubField> fields = await femApi.getSubfield(farm.id, field.id,
        subfieldId: selectionState.subfield!.id);
    SubField subfield = fields[0];

    List<Polygon> subFieldPolygons = [];
    var geom = subfield.geom;
    if (geom == null) {
      return SmashUI.errorWidget("Could not load subfield geometry.");
    }
    List<double> wsen = geom.bbox;
    List<List<List<double>>> coordinates = geom.coordinates;
    for (List<List<double>> polygonCoords in coordinates) {
      var pointsList =
          polygonCoords.map((coords) => LatLng(coords[1], coords[0])).toList();
      final poly = Polygon(
        points: pointsList,
        color: FemColors.mainDanger,
        borderColor: FemColors.mainDanger,
        borderStrokeWidth: 5,
      );
      subFieldPolygons.add(poly);
    }

    Map<String, dynamic> errorMap = {};

    // get all rows for the subfield
    List<FieldRow> rows = await femApi.getRows(farm.id, field.id,
        subfieldId: subfield.id, error: errorMap);
    List<Polyline> rowsPolylines = [];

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
        rowsPolylines.add(line);
      }
    }

    var backgroundMap = await FemMaps.getMapFromPreferences();

    bool? allPlants =
        await GpPreferences().getBoolean(FemApi.APP_ALL_PLANTS, false);

    var fmap = SmashMapWidget();
    fmap.setInitParameters(
      maxZoom: 25,
      initBounds: JTS.Envelope.fromCoordinates(
          JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
    );
    fmap.addPostLayer(backgroundMap);
    fmap.addPostLayer(PolygonLayer(
      key: ValueKey("FEM_SUBFIELDS_LAYER"),
      polygons: subFieldPolygons,
    ));
    fmap.addPostLayer(PolylineLayer(
        key: ValueKey("FEM_ROWS_LAYER"), polylines: rowsPolylines));
    fmap.addPostLayer(GpsPositionLayer());

    errorMap = {};
    if (allPlants!) {
      List<FieldPlant> plants = await femApi.getPlants(farm.id, field.id,
          subfieldId: subfield.id, error: errorMap);
      // get all plants for the field
      List<Marker> points = [];
      for (FieldPlant plant in plants) {
        var plantgeom = plant.geom;
        final LatLng location =
            LatLng(plantgeom!.coordinates[1], plantgeom.coordinates[0]);
        final marker = Marker(
            point: location,
            builder: (ctx) {
              return ConstrainedBox(
                  constraints: BoxConstraints.tight(const Size(1, 1)),
                  child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                          onTap: () async {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GenericFormView(
                                      FemFormNames.PLANTS, plant.id!),
                                ));
                          },
                          child: const Icon(
                            Icons.circle,
                            size: 10,
                            color: Color.fromRGBO(255, 0, 0, 0.8),
                          ))));
              // return IconButton(
              //   onPressed: () async {
              //     Navigator.push(
              //         context,
              //         MaterialPageRoute(
              //             builder: (context) => PlantDataPage(farmId, field,
              //                 plant: plant, row: null)));
              //   },
              //   icon: const Icon(Icons.circle),
              //   color: FemColors.mainDanger,
              //   iconSize: 10.0,
              //   padding: EdgeInsets.zero,
              //   constraints: const BoxConstraints(),
              // );
              // return MarkerIcon(Icons.circle, FemColors.mainDanger, 10.0, null,
              //     null, FemColors.mainBackground.withAlpha(90));
            });
        points.add(marker);
      }
      fmap.addPostLayer(
          MarkerLayer(key: ValueKey("FEM_PLANTS_LAYER"), markers: points));
    }

    var map = Container(
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: fmap,
    );
    String fieldview = field.name;
    if (farm.short_code != null) {
      fieldview += " (${farm.short_code})";
    } else {
      fieldview += " (${farm.name})";
    }
    var infoList = [
      ["Parent Field", fieldview, MdiIcons.formatTitle],
      ["Subfield name", subfield.name, MdiIcons.identifier],
      //TODO add check is soilName and managementName is not null
      if (subfield.managementName != null)
        ["Management", subfield.managementName, MdiIcons.compost],
      ["Area (m²)", subfield.area, MdiIcons.vectorSquare],
      [
        "Position",
        "Lon: ${subfield.centroid!.coordinates[0].toStringAsFixed(7)}  Lat: ${subfield.centroid!.coordinates[1].toStringAsFixed(7)}",
        MdiIcons.crosshairsGps
      ],
    ];
    for (MapEntry entry in subfield.lastsMap.entries) {
      String label = "";
      if (entry.key.endsWith("_material")) {
        label = "Active material";
      } else {
        label = entry.key.replaceAll("_", " ");
      }
      infoList.add([label.toCapitalized(), entry.value, MdiIcons.information]);
    }

    for (MapEntry entry in subfield.statsMap.entries) {
      if (entry.value != null && entry.value > 0) {
        String label = entry.key.replaceAll("_", " ");
        infoList
            .add([label.toCapitalized(), entry.value, MdiIcons.information]);
      }
    }
    if (subfield.note != null)
      infoList.add(["Note", subfield.note, MdiIcons.information]);
    var infoTiles = infoList
        .map((e) => ListTile(
              leading: Icon(e[2] as IconData,
                  size: 50, color: FemColors.mainDecorations),
              title: FemUI.getListTileTitle(e[0] as String),
              subtitle: FemUI.getListTileText(e[1].toString()),
            ))
        .toList();

    var pad = 5.0;
    var space = 10.0;
    var width = ScreenUtilities.getWidth(context);
    var halfWidth = width / 2 - pad - space;
    width = width - pad - space;
    var height = ScreenUtilities.getHeight(context) - pad;

    var infoCard = Container(
      width: halfWidth,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: SingleChildScrollView(
        child: ListView(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          children: infoTiles,
        ),
      ),
    );

    if (_isLandscape) {
      return Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
        child: Stack(children: [
          Center(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  child: map,
                  width: halfWidth,
                ),
                const SizedBox(width: 20),
                SizedBox(
                  child: infoCard,
                  width: halfWidth,
                ),
              ],
            ),
          ),
          getEditButton(context, subfield)
        ]),
      );
    } else {
      return Stack(children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              child: infoCard,
              height: height,
            ),
            const SizedBox(width: 20),
            SizedBox(
              child: map,
              height: height,
            ),
          ],
        ),
        getEditButton(context, subfield),
      ]);
    }
  }

  Align getEditButton(BuildContext context, SubField subfield) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FloatingActionButton(
          tooltip: "Edit subfield.",
          onPressed: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericFormView(
                    FemFormNames.SUBFIELD,
                    subfield.id!,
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
