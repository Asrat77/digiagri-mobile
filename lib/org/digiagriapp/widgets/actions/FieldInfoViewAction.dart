import 'package:cached_network_image/cached_network_image.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:digiagriapp/org/digiagriapp/api/api_connection.dart';
import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/GenericMapFormView.dart';
import 'package:digiagriapp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/materials/MaterialDataPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/FieldPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/ImageUploadButton.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/irrigationdata_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:smashlibs/smashlibs.dart';
import 'package:swipe_image_gallery/swipe_image_gallery.dart';
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';

class FieldInfoViewAction extends AbstractToolbarAction {
  @override
  String getName() {
    return "Info";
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
          context, projectState, selectionState.farm.id, selectionState.field!),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getFieldData(BuildContext context,
      FemProjectState projectState, int farmId, Field field) async {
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

    List<Polygon> polygons = [];
    var geom = field.geom;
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
        await femApi.getSubfield(farmId, field.id, error: errorMap);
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
        await femApi.getFieldRows(farmId, field.id, error: errorMap);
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
    List<FieldImage> imagesList =
        await femApi.getFieldImageIds(farmId, field.id);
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

    // var mapController = MapController();
    // var fmap = FlutterMap(
    //   mapController: mapController,
    //   options: MapOptions(
    //       // onMapCreated: (mapController) {
    //       //   mapController.fitBounds(LatLngBounds(
    //       //       LatLng(wsen[1], wsen[0]), LatLng(wsen[3], wsen[2])));
    //       // },
    //       bounds:
    //           LatLngBounds(LatLng(wsen[1], wsen[0]), LatLng(wsen[3], wsen[2])),
    //       plugins: [
    //         GpsPositionPlugin(),
    //       ]),
    //   layers: [
    //     backgroundMap,
    //     PolygonLayer(
    //       polygons: polygons,
    //     ),
    //     PolylineLayerOptions(polylines: polylines),
    //     GpsPositionPluginOption(),
    //   ],
    // );

    errorMap = {};
    List<FieldPlant> plants =
        await femApi.getFieldPlants(farmId, field.id, error: errorMap);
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
                                  builder: (context) => GenericMapFormView(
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
    ListTile? material;
    ListTile? irrigation;
    var infoList = [
      ["Parent Farm", field.parentFarmName, MdiIcons.formatTitle],
      ["Field Name", field.name, MdiIcons.formatTitle],
      ["Field Id", field.id, MdiIcons.identifier],
      ["Soil", field.soil, MdiIcons.terrain],
      [
        "Position",
        "Lon: ${field.centroid.coordinates[0].toStringAsFixed(7)}  Lat: ${field.centroid.coordinates[1].toStringAsFixed(7)}",
        MdiIcons.crosshairsGps
      ],
    ];
    if (field.material is String) {
      material = ListTile(
        leading:
            Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
        title: FemUI.getListTileTitle(field.material as String),
      );
    } else {
      List<Widget> widgets = field.material.map((d) {
        var id = d['id'];
        var name = d['text'];
        if (d['active'] == true) {
          if (_isLargeScreen) {
            name = name.toString().split(',')[0];
          }
          return Row(
            children: <Widget>[
              Expanded(
                flex: 5,
                child: FemUI.getListTileText(name),
              ),
              IconButton(
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                MaterialDataPage(farmId, field, id)));
                  },
                  icon: const Icon(MdiIcons.play))
            ],
          );
        } else {
          return Row();
        }
      }).toList();

      material = ListTile(
        leading:
            Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
        title: FemUI.getListTileTitle('Active cultivars'),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          children: widgets,
        ),
      );
    }

    if (field.irrigation.isNotEmpty) {
      List<Widget> widgets = field.irrigation.map((d) {
        var id = d['id'];
        var name = d['text'];
        if (d['active'] == true) {
          if (_isLargeScreen) {
            name = name.toString().split(',')[0];
          }
          return Row(
            children: <Widget>[
              Expanded(
                flex: 5,
                child: FemUI.getListTileText(name),
              ),
              IconButton(
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                IrrigationDataPage(farmId, field, id)));
                  },
                  icon: const Icon(MdiIcons.play))
            ],
          );
        } else {
          return Row();
        }
      }).toList();

      irrigation = ListTile(
        leading: Icon(MdiIcons.waterPump,
            size: 50, color: FemColors.mainDecorations),
        title: FemUI.getListTileTitle('Active irrigations'),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          children: widgets,
        ),
      );
    }

    var infoTiles = infoList
        .map((e) => ListTile(
              leading: Icon(e[2] as IconData,
                  size: 50, color: FemColors.mainDecorations),
              title: FemUI.getListTileTitle(e[0] as String),
              subtitle: FemUI.getListTileText(e[1].toString()),
            ))
        .toList();
    if (material != null) {
      infoTiles.add(material);
    }
    if (irrigation != null) {
      infoTiles.add(irrigation);
    }

    var pad = 5.0;
    var space = 10.0;
    var width = ScreenUtilities.getWidth(context);
    var halfWidth = width / 2 - pad - space;
    width = width - pad - space;
    var height = ScreenUtilities.getHeight(context) - pad;

    var token = await femApi.getToken();
    Container? tabButtons;

    var addImageButton = Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ImageUploadButton(farmId, field),
    );
    if (imagesList.isNotEmpty) {
      TextButton imageButton =
          makeImageButton(context, imagesList, femApi, farmId, field, token);

      tabButtons = Container(
        height: 70,
        color: FemColors.mainDecorations,
        child: ButtonBar(
          children: [addImageButton, imageButton],
        ),
      );
    } else {
      tabButtons = Container(
        height: 70,
        color: FemColors.mainDecorations,
        child: ButtonBar(
          children: [addImageButton],
        ),
      );
    }
    var infoCard = Container(
      width: halfWidth,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            tabButtons,
            ListView(
              scrollDirection: Axis.vertical,
              shrinkWrap: true,
              children: infoTiles,
            )
          ],
        ),
      ),
    );

    if (_isLandscape) {
      return Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
        child: Center(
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
      );
    } else {
      return Column(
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
      );
    }
  }

  TextButton makeImageButton(BuildContext context, List<FieldImage> imagesList,
      FemApi femApi, int farmId, Field field, String token) {
    var imageButton = TextButton(
      style: SmashUI.defaultFlatButtonStyle(color: FemColors.mainBackground),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          "images",
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              color: FemColors.mainBackground,
              fontWeight: FontWeight.bold,
              fontSize: 22),
        ),
      ),
      onPressed: () {
        SwipeImageGallery(
          context: context,
          // onSwipe: (index) => print(index),
          itemBuilder: (context, index) {
            var image = imagesList[index];
            var fieldImageUrl =
                femApi.getFieldImageUrl(farmId, field.id, image.id);

            var height = ScreenUtilities.getHeight(context);
            return Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    flex: 10,
                    child: CachedNetworkImage(
                        // height: height * 0.7,
                        key: ValueKey(image.id),
                        imageUrl: fieldImageUrl,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) {
                          return Center(
                              child: SmashUI.errorWidget(
                                  "Unable to load image with id: ${image.id}"));
                        },
                        httpHeaders: {
                          "Authorization": "TOKEN $token",
                        }),
                  ),
                  Expanded(
                      flex: 1,
                      child: FemUI.getChartTitle(
                          "${image.sensor} / ${image.timestamp}")),
                ],
              ),
            );
          },
          backgroundColor: FemColors.mainBackground,
          itemCount: imagesList.length,
        ).show();
      },
    );
    return imageButton;
  }
}
