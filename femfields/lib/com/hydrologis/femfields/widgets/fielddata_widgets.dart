import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fem_api/fem_api.dart';
import 'package:femfields/com/hydrologis/femfields/core/gps_position_plugin.dart';
import 'package:femfields/com/hydrologis/femfields/core/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/chart_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

/// Page that shows the field data.
///
/// This includes the map and info parts and the charts available from the
/// downloaded data.
class FieldDataPage extends StatefulWidget {
  const FieldDataPage({Key? key, required this.farmId, required this.field})
      : super(key: key);
  final Field field;
  final int farmId;

  @override
  State<FieldDataPage> createState() => _FieldDataPageState();
}

class _FieldDataPageState extends State<FieldDataPage> {
  late bool _isLandscape;
  List<ChartData>? dataList;
  List<bool> expansionPanelItemIsOpenList = [true];
  final ValueNotifier panelIdValue = ValueNotifier("info");

  @override
  Widget build(BuildContext context) {
    ProjectState projectState =
        Provider.of<ProjectState>(context, listen: true);
    _isLandscape = !ScreenUtilities.isPortrait(context);

    Widget? mainWidget;
    if (projectState.getToken() == null) {
      mainWidget = Center(
        child: SmashUI.errorWidget(
            "Please login to the server in the settings page to use the app."),
      );
    } else {
      mainWidget = FutureBuilder(
        builder: (context, projectSnap) {
          if (projectSnap.hasError) {
            return SmashUI.errorWidget(projectSnap.error.toString());
          } else if (projectSnap.connectionState == ConnectionState.none ||
              projectSnap.data == null) {
            return SmashCircularProgress(label: "Loading data...");
          }

          Widget widget = projectSnap.data! as Widget;

          return SingleChildScrollView(
            child: widget,
          );
        },
        future:
            _getFieldData(context, projectState, widget.farmId, widget.field),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText("Details of field: ${widget.field.name}",
              bold: true, color: FemColors.mainBackground),
        ),
      ),
      body: mainWidget,
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getFieldData(BuildContext context, ProjectState projectState,
      int farmId, Field field) async {
    List<Widget> widgets = [];
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    widgets.add(Padding(
      padding: const EdgeInsets.all(15.0),
      child: FemUI.getTitle("Field: ${field.name} (${field.id})"),
    ));

    var geom = field.geom;
    List<double> wsen = geom.bbox;
    List<Polygon> polygons = [];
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

    // get all rows for the field
    List<FieldRow> rows = await femApi.getFieldRows(farmId, field.id);
    List<Polyline> polylines = [];

    for (FieldRow row in rows) {
      var rowgeom = row.geom;
      List<List<double>> rowcoords = rowgeom.coordinates;
      var pointsList =
          rowcoords.map((coords) => LatLng(coords[1], coords[0])).toList();
      final line = Polyline(
        points: pointsList,
        color: FemColors.mainWarning,
        strokeWidth: 3,
      );
      polylines.add(line);
    }

    // get all plants for the field
    List<FieldPlant> plants = await femApi.getFieldPlants(farmId, field.id);
    List<Marker> points = [];
    for (FieldPlant plant in plants) {
      var plantgeom = plant.geom;
      final LatLng location =
          LatLng(plantgeom.coordinates[0], plantgeom.coordinates[1]);
      final marker = Marker(
          point: location,
          builder: (ctx) {
            return MarkerIcon(
                Icons.circle,
                FemColors.mainDanger,
                10.0,
                plant.name,
                SmashColors.mainTextColorNeutral,
                FemColors.mainBackground.withAlpha(90));
          });
      points.add(marker);
    }

    // get images
    List<FieldImage> imagesList =
        await femApi.getFieldImageIds(farmId, field.id);

    var mapController = MapController();
    var map = Container(
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: FlutterMap(
        mapController: mapController,
        options: MapOptions(
            bounds: LatLngBounds(
                LatLng(wsen[1], wsen[0]), LatLng(wsen[3], wsen[2])),
            plugins: [
              GpsPositionPlugin(),
            ]),
        layers: [
          TileLayerOptions(
              urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
              subdomains: ['a', 'b', 'c']),
          PolygonLayerOptions(
            polygons: polygons,
          ),
          PolylineLayerOptions(polylines: polylines),
          MarkerLayerOptions(markers: points),
          GpsPositionPluginOption(),
        ],
      ),
    );

    var infoList = [
      ["Parent Farm", field.parentFarmName, MdiIcons.formatTitle],
      ["Field Name", field.name, MdiIcons.formatTitle],
      ["Field Id", field.id, MdiIcons.identifier],
      ["Soil", field.soil, MdiIcons.terrain],
      ["Design", field.design, MdiIcons.pencilRuler],
      [
        "Position",
        "Lon: ${field.centroid.coordinates[0].toStringAsFixed(7)}  Lat: ${field.centroid.coordinates[1].toStringAsFixed(7)}",
        MdiIcons.crosshairsGps
      ],
    ];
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
    var height = ScreenUtilities.getHeight(context) * 4 / 5 - pad;

    var tabStrings = ["info"];
    // imagesList.sort();
    for (var image in imagesList) {
      tabStrings.add("img ${image.id}");
    }

    var tabBodies = <Widget>[
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: infoTiles,
        ),
      )
    ];
    for (var image in imagesList) {
      // String imageBase64 =
      //     await femApi.getFieldImage(farmId, field.id, image);

      // var imageWidget = SizedBox(
      //   width: halfWidth - 80,
      //   height: height - 90,
      //   child: Image.memory(
      //     base64Decode(imageBase64),
      //   ),
      // );
      // tabBodies.add(imageWidget);

      var fieldImageUrl = femApi.getFieldImageUrl(farmId, field.id, image.id);
      tabBodies.add(CachedNetworkImage(
          imageUrl: fieldImageUrl,
          // imageBuilder: ...,
          placeholder: (context, url) => const CircularProgressIndicator(),
          errorWidget: (context, url, error) {
            print(error);
            return const Icon(Icons.error);
          },
          httpHeaders: {
            "Authorization": "TOKEN ${femApi.getToken()}",
          }));
    }

    var tabbedPanel = ValueListenableBuilder(
      valueListenable: panelIdValue,
      builder: (context, snapshot, child) {
        var index = tabStrings.indexOf(panelIdValue.value);
        return tabBodies[index];
      },
    );

    var tabButtons = ValueListenableBuilder(
      valueListenable: panelIdValue,
      builder: (context, snapshot, child) {
        var tabHeaders = tabStrings
            .map((s) => TextButton(
                  style: SmashUI.defaultFlatButtonStyle(
                      color: s != panelIdValue.value
                          ? FemColors.mainBackground
                          : FemColors.mainWarning),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: FemUI.getTabText(s),
                  ),
                  onPressed: () {
                    panelIdValue.value = s;
                  },
                ))
            .toList();
        return Container(
          height: 80,
          color: FemColors.mainDecorations,
          child: ButtonBar(
            children: tabHeaders,
          ),
        );
      },
    );

    var infoCard = Container(
      height: height,
      width: halfWidth,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          tabButtons,
          tabbedPanel,
        ],
      ),
    );

    if (_isLandscape) {
      if (height > FemUI.MAX_DETAILPAGE_PANELS_HEIGHT) {
        height = FemUI.MAX_DETAILPAGE_PANELS_HEIGHT;
      }
      widgets.add(Padding(
        padding: EdgeInsets.only(top: 15, bottom: 25, left: pad, right: pad),
        child: Row(
          children: [
            SizedBox(
              width: halfWidth,
              height: height,
              child: map,
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: halfWidth,
              height: height,
              child: infoCard,
            ),
          ],
        ),
      ));
    } else {
      widgets.add(Padding(
        padding: EdgeInsets.only(top: 15, bottom: 25, left: pad, right: pad),
        child: SizedBox(
          width: width,
          height: height,
          child: infoCard,
        ),
      ));
      height = width * 3 / 2;
      widgets.add(Padding(
        padding: EdgeInsets.only(top: 15, bottom: 25, left: pad, right: pad),
        child: SizedBox(
          width: width,
          height: height,
          child: map,
        ),
      ));
    }

    dataList ??= await femApi.getFieldData(farmId, field.id);

    if (dataList!.isNotEmpty) {
      List<Widget> charts = [];
      List<Widget> chartWidgets = [];
      for (var chartData in dataList!) {
        var chartCont = ChartWidget(chartData);

        if (_isLandscape) {
          charts.add(chartCont);
          if (charts.length == 2) {
            chartWidgets.add(Row(
              children: charts,
            ));
            charts = [];
          }
        } else {
          chartWidgets.add(chartCont);
        }
      }

      var chartPanel = ExpansionPanel(
        headerBuilder: (context, isExpanded) {
          return FemUI.getTitle("Charts");
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: chartWidgets,
        ),
        isExpanded: expansionPanelItemIsOpenList[0],
        canTapOnHeader: true,
      );

      var expList = ExpansionPanelList(
        children: [
          chartPanel,
        ],
        expansionCallback: (panelIndex, isExpanded) {
          setState(() {
            expansionPanelItemIsOpenList[panelIndex] = !isExpanded;
          });
        },
      );

      widgets.add(expList);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }
}
