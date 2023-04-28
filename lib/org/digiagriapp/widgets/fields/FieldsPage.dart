import 'dart:convert';

import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'FieldDataPage.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;

/// Page that shows the fields list for a given [Farm].
class FieldsPage extends StatefulWidget {
  const FieldsPage({Key? key, required this.farm}) : super(key: key);
  final Farm farm;

  @override
  State<FieldsPage> createState() => _FieldsPageState();
}

class _FieldsPageState extends State<FieldsPage> {
  late double _screenWidth;
  late bool _isLargeScreen;
  Widget? visibleWidget;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: true);
    _screenWidth = ScreenUtilities.getWidth(context);
    _isLargeScreen = ScreenUtilities.isLargeScreen(context);

    if (projectState.getToken() == null) {
      visibleWidget = Center(
        child: SmashUI.errorWidget(
            "Please login to the server in the settings page to use the app."),
      );
    } else {
      if (visibleWidget == null) {
        visibleWidget = getFieldsListWidget(context, projectState);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText("Fields for farm: ${widget.farm.name}",
              bold: true, color: FemColors.mainBackground),
        ),
      ),
      body: visibleWidget!,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        height: 60,
        color: FemColors.mainDecorations,
        child: Row(
          children: <Widget>[
            Spacer(flex: 1),
            TextButton(
              style: SmashUI.defaultFlatButtonStyle(
                  color: FemColors.mainBackground),
              child: FemUI.getBottomBarText("Fields list"),
              onPressed: () async {
                visibleWidget = getFieldsListWidget(context, projectState);
                setState(() {});
              },
            ),
            Spacer(flex: 1),
            TextButton(
              style: SmashUI.defaultFlatButtonStyle(
                  color: FemColors.mainBackground),
              child: FemUI.getBottomBarText("Map view"),
              onPressed: () async {
                visibleWidget = getMapViewWidget(context, projectState);
                setState(() {});
              },
            ),
            Spacer(flex: 1),
            TextButton(
              style: SmashUI.defaultFlatButtonStyle(
                  color: FemColors.mainBackground),
              child: FemUI.getBottomBarText("Sampling"),
              onPressed: () async {
                visibleWidget = Center(
                  child: SmashUI.titleText("TODO",
                      bold: true, textAlign: TextAlign.center),
                );
                setState(() {});
              },
            ),
            Spacer(flex: 1),
            TextButton(
              style: SmashUI.defaultFlatButtonStyle(
                  color: FemColors.mainBackground),
              child: FemUI.getBottomBarText("Machines"),
              onPressed: () async {
                visibleWidget = Center(
                  child: SmashUI.titleText("TODO",
                      bold: true, textAlign: TextAlign.center),
                );
                setState(() {});
              },
            ),
            Spacer(flex: 1),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Add new field',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget getFieldsListWidget(
      BuildContext context, FemProjectState projectState) {
    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.data == null) {
          return SmashCircularProgress(label: "Loading data...");
        }

        List<Widget> rows = projectSnap.data! as List<Widget>;

        return SingleChildScrollView(
          child: Column(
            children: rows,
          ),
        );
      },
      future: getFields(context, projectState, widget.farm.id),
    );
  }

  Widget getMapViewWidget(BuildContext context, FemProjectState projectState) {
    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.data == null) {
          return SmashCircularProgress(label: "Loading data...");
        }

        Widget map = projectSnap.data! as Widget;

        return map;
      },
      future: getMaps(context, projectState, widget.farm.id),
    );
  }

  Future<Widget> getMaps(
      BuildContext context, FemProjectState projectState, int farmId) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return Container();
    }
    List<Field> fieldsList = await femApi.getFields(farmId);
    List<Polygon> polygons = [];
    JTS.Envelope env = JTS.Envelope.empty();
    for (Field field in fieldsList) {
      var geom = field.geom;
      List<double> wsen = geom.bbox;
      env.expandToInclude(wsen[0], wsen[1]);
      env.expandToInclude(wsen[2], wsen[3]);
      List<List<List<List<double>>>> coordinates = geom.coordinates;
      List<List<List<double>>> polygonsList = coordinates[0];
      for (List<List<double>> polygonCoords in polygonsList) {
        var pointsList = polygonCoords
            .map((coords) => LatLng(coords[1], coords[0]))
            .toList();
        final poly = Polygon(
          points: pointsList,
          color: FemColors.mainDanger,
          borderColor: FemColors.mainDanger,
          borderStrokeWidth: 5,
        );
        polygons.add(poly);
      }
    }

    var backgroundMap = await FemMaps.getMapFromPreferences();
    var mapController = MapController();
    var fmap = FlutterMap(
      key: ValueKey("value"),
      mapController: mapController,
      options: MapOptions(
          onMapCreated: (mapController) {
            mapController.fitBounds(
              LatLngBounds(LatLng(env.getMinY(), env.getMinX()),
                  LatLng(env.getMaxY(), env.getMaxX())),
            );
          },
          bounds: LatLngBounds(LatLng(env.getMinY(), env.getMinX()),
              LatLng(env.getMaxY(), env.getMaxX())),
          plugins: [
            GpsPositionPlugin(),
          ]),
      layers: [
        backgroundMap,
        PolygonLayerOptions(
          polygons: polygons,
        ),
        GpsPositionPluginOption(),
      ],
    );
    return fmap;
  }

  /// Get the fields data from the server for a given [farmId] and generate
  /// all widgets from these.
  Future<List<Widget>> getFields(
      BuildContext context, FemProjectState projectState, int farmId) async {
    List<Widget> rows = [];
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return rows;
    }
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
    List<Field> fieldsList = await femApi.getFields(farmId);
    for (Field field in fieldsList) {
      var culti = field.currentCulti.split(',')[0];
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
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SmashUI.normalText("Current cultivation: $culti"),
                      SmashUI.normalText("Soil type: ${field.soil}"),
                    ],
                  ),
                ),
              ),
              if (_isLargeScreen)
                Expanded(
                  flex: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(15),
                    title: SmashUI.titleText("Statistics",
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
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                FieldDataPage(farmId: farmId, field: field)));
                  },
                  icon: const Icon(MdiIcons.play))
            ],
          ),
        ),
      );
      rows.add(row);
    }
    return rows;
  }
}
