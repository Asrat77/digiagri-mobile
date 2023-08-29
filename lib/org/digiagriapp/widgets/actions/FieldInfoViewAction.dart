import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/irrigationdata_widgets.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/materials/MaterialDataPage.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class FieldInfoViewAction extends AbstractToolbarAction {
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
      future: _getFieldData(
          context, projectState, selectionState.farm, selectionState.field!),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getFieldData(BuildContext context,
      FemProjectState projectState, Farm farm, Field infield) async {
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
        color: FemColors.mainDanger,
        borderColor: FemColors.mainDanger,
        borderStrokeWidth: 5,
      );
      polygons.add(poly);
    }

    Map<String, dynamic> errorMap = {};
    // get all subfield for the field
    List<SubField> subfields =
        await femApi.getSubfield(farm.id, field.id, error: errorMap);
    List<Polygon> subfield_polygons = [];
    for (SubField subfield in subfields) {
      var subgeom = subfield.geom;
      if (subgeom != null) {
        List<List<List<double>>> coordinates = subgeom.coordinates;
        List<List<double>> polygonsList = coordinates[0];
        var pointsList =
            polygonsList.map((coords) => LatLng(coords[1], coords[0])).toList();
        final poly = Polygon(
          points: pointsList,
          color: FemColors.mainDangerDark,
          borderColor: FemColors.mainDangerDark,
          borderStrokeWidth: 2,
        );
        subfield_polygons.add(poly);
      }
    }

    // get all rows for the field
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

    // get images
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
      key: ValueKey("FEM_FIELDS_LAYER"),
      polygons: polygons,
    ));
    fmap.addPostLayer(PolygonLayer(
      key: ValueKey("FEM_SUBFIELDS_LAYER"),
      polygons: subfield_polygons,
    ));
    fmap.addPostLayer(
        PolylineLayer(key: ValueKey("FEM_ROWS_LAYER"), polylines: polylines));
    fmap.addPostLayer(GpsPositionLayer());

    errorMap = {};
    List<FieldPlant> plants =
        await femApi.getPlants(farm.id, field.id, error: errorMap);
    if (allPlants!) {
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
              //             builder: (context) => PlantDataPage(farm.id, field,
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
    // ListTile? material;
    // ListTile? irrigation;
    String fieldview = field.name;
    if (farm.short_code != null) {
      fieldview += " (${farm.short_code})";
    } else {
      fieldview += " (${farm.name})";
    }
    var infoList = [
      ["Field Name", fieldview, MdiIcons.formatTitle],
      if (field.soilName != null) ["Soil", field.soilName, MdiIcons.terrain],
      if (field.managementName != null)
        ["Management", field.managementName, MdiIcons.compost],
      ["Area (m²)", field.area, MdiIcons.vectorSquare],
      [
        "Position",
        "Lon: ${field.centroid!.coordinates[0].toStringAsFixed(7)}  Lat: ${field.centroid!.coordinates[1].toStringAsFixed(7)}",
        MdiIcons.crosshairsGps
      ],
    ];
    for (MapEntry entry in field.lastsMap.entries) {
      String label = "";
      if (entry.key.endsWith("_material")) {
        label = "Active material";
      } else {
        label = entry.key.replaceAll("_", " ");
      }
      infoList.add([label.toCapitalized(), entry.value, MdiIcons.information]);
    }
    for (MapEntry entry in field.statsMap.entries) {
      if (entry.value != null && entry.value > 0) {
        String label = entry.key.replaceAll("_", " ");
        infoList
            .add([label.toCapitalized(), entry.value, MdiIcons.information]);
      }
    }
    if (field.note != null)
      infoList.add(["Note", field.note, MdiIcons.information]);
    // if (field.material.isNotEmpty) {
    //   if (field.material is String) {
    //     material = ListTile(
    //       leading:
    //           Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
    //       title: FemUI.getListTileTitle(field.material as String),
    //     );
    //   } else {
    //     List<Widget> widgets = field.material.map((d) {
    //       var id = d['id'];
    //       var name = d['text'];
    //       if (d['active'] == true) {
    //         if (_isLargeScreen) {
    //           name = name.toString().split(',')[0];
    //         }
    //         return Row(
    //           children: <Widget>[
    //             Expanded(
    //               flex: 5,
    //               child: FemUI.getListTileText(name),
    //             ),
    //             IconButton(
    //                 onPressed: () async {
    //                   Navigator.push(
    //                       context,
    //                       MaterialPageRoute(
    //                           builder: (context) =>
    //                               MaterialDataPage(farm.id, field, id)));
    //                 },
    //                 icon: Icon(MdiIcons.play))
    //           ],
    //         );
    //       } else {
    //         return Row();
    //       }
    //     }).toList();

    //     material = ListTile(
    //       leading:
    //           Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
    //       title: FemUI.getListTileTitle('Active cultivars'),
    //       subtitle: Column(
    //         mainAxisSize: MainAxisSize.min,
    //         children: widgets,
    //       ),
    //     );
    //   }
    // }

    // if (field.irrigation.isNotEmpty) {
    //   List<Widget> widgets = field.irrigation.map((d) {
    //     var id = d['id'];
    //     var name = d['text'];
    //     if (d['active'] == true) {
    //       if (_isLargeScreen) {
    //         name = name.toString().split(',')[0];
    //       }
    //       return Row(
    //         children: <Widget>[
    //           Expanded(
    //             flex: 5,
    //             child: FemUI.getListTileText(name),
    //           ),
    //           IconButton(
    //               onPressed: () async {
    //                 Navigator.push(
    //                     context,
    //                     MaterialPageRoute(
    //                         builder: (context) =>
    //                             IrrigationDataPage(farm.id, field, id)));
    //               },
    //               icon: Icon(MdiIcons.play))
    //         ],
    //       );
    //     } else {
    //       return Row();
    //     }
    //   }).toList();

    //   if (widgets.length > 0) {
    //     irrigation = ListTile(
    //       leading: Icon(MdiIcons.waterPump,
    //           size: 50, color: FemColors.mainDecorations),
    //       title: FemUI.getListTileTitle('Active irrigations'),
    //       subtitle: Column(
    //         mainAxisSize: MainAxisSize.min,
    //         children: widgets,
    //       ),
    //     );
    //   }
    // }

    var infoTiles = infoList
        .map((e) => ListTile(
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
      child: ListView(
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        children: infoTiles,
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
          getEditButton(context, field)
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
          tooltip: "Edit field.",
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
