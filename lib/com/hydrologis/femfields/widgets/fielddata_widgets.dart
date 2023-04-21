import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dart_hydrologis_utils/dart_hydrologis_utils.dart'
    hide TextStyle;
import 'package:femfields/com/hydrologis/femfields/api/auth/api_connection.dart';
import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';
import 'package:femfields/com/hydrologis/femfields/api/utils/utils.dart';
import 'package:femfields/com/hydrologis/femfields/core/gps_position_plugin.dart';
import 'package:femfields/com/hydrologis/femfields/core/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/chart_widget.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/irrigations_widget.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/designs_widget.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/rows_widget.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/plants_widget.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/plantdata_widgets.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/designdata_widgets.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/irrigationdata_widgets.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:swipe_image_gallery/swipe_image_gallery.dart';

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
  late bool _isLargeScreen;
  List<ChartData>? dataList;
  List<ChartData>? remoteList;
  List<IrrigationData>? irriList;
  List<DesignData>? designList;
  List<bool> expansionPanelItemIsOpenList = [];

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: true);
    _isLandscape = !ScreenUtilities.isPortrait(context);
    _isLargeScreen = !ScreenUtilities.isLargeScreen(context);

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
  Future<Widget> _getFieldData(BuildContext context,
      FemProjectState projectState, int farmId, Field field) async {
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
        strokeWidth: 2,
        borderColor: FemColors.grayBackground,
        borderStrokeWidth: 3,
      );
      polylines.add(line);
    }

    // get images
    List<FieldImage> imagesList =
        await femApi.getFieldImageIds(farmId, field.id);
    var backgroundMap = await FemMaps.getMapFromPreferences();

    bool? allPlants =
        await GpPreferences().getBoolean(FemApi.APP_ALL_PLANTS, false);

    var mapController = MapController();
    var fmap = FlutterMap(
      mapController: mapController,
      options: MapOptions(
          // onMapCreated: (mapController) {
          //   mapController.fitBounds(LatLngBounds(
          //       LatLng(wsen[1], wsen[0]), LatLng(wsen[3], wsen[2])));
          // },
          bounds:
              LatLngBounds(LatLng(wsen[1], wsen[0]), LatLng(wsen[3], wsen[2])),
          plugins: [
            GpsPositionPlugin(),
          ]),
      layers: [
        backgroundMap,
        PolygonLayerOptions(
          polygons: polygons,
        ),
        PolylineLayerOptions(polylines: polylines),
        GpsPositionPluginOption(),
      ],
    );

    List<FieldPlant> plants = await femApi.getFieldPlants(farmId, field.id);
    if (allPlants!) {
      // get all plants for the field
      List<Marker> points = [];
      for (FieldPlant plant in plants) {
        var plantgeom = plant.geom;
        final LatLng location =
            LatLng(plantgeom.coordinates[1], plantgeom.coordinates[0]);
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
                                    builder: (context) => PlantDataPage(
                                        farmId, field,
                                        plant: plant, row: null)));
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
      fmap.layers.add(MarkerLayerOptions(markers: points));
    }

    var map = Container(
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: fmap,
    );
    ListTile? design;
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
    if (field.design is String) {
      design = ListTile(
        leading:
            Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
        title: FemUI.getListTileTitle(field.design as String),
      );
    } else {
      List<Widget> widgets = field.design.map((d) {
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
                                DesignDataPage(farmId, field, id)));
                  },
                  icon: const Icon(MdiIcons.play))
            ],
          );
        } else {
          return Row();
        }
      }).toList();

      design = ListTile(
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
    if (design != null) {
      infoTiles.add(design);
    }
    if (irrigation != null) {
      infoTiles.add(irrigation);
    }

    var pad = 5.0;
    var space = 10.0;
    var width = ScreenUtilities.getWidth(context);
    var halfWidth = width / 2 - pad - space;
    width = width - pad - space;
    var height = ScreenUtilities.getHeight(context) * 4 / 5 - pad;

    var token = await femApi.getToken();

    var addImageButton = Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ImageUploadButton(farmId, field),
    );
    Container? tabButtons;
    if (imagesList.isNotEmpty) {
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
              return Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CachedNetworkImage(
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
                    FemUI.getChartTitle("${image.sensor} / ${image.timestamp}"),
                  ],
                ),
              );
            },
            backgroundColor: FemColors.mainBackground,
            itemCount: imagesList.length,
          ).show();
        },
      );

      tabButtons = Container(
        height: 80,
        color: FemColors.mainDecorations,
        child: ButtonBar(
          children: [addImageButton, imageButton],
        ),
      );
    } else {
      tabButtons = Container(
        height: 80,
        color: FemColors.mainDecorations,
        child: ButtonBar(
          children: [addImageButton],
        ),
      );
    }
    var infoCard = Container(
      height: height,
      width: halfWidth,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tabButtons != null) tabButtons,
          SizedBox(
            height: height - 100,
            child: ListView(
              shrinkWrap: true,
              children: infoTiles,
            ),
          ),
        ],
      ),
    );

    if (_isLandscape) {
      // if (height > FemUI.MAX_DETAILPAGE_PANELS_HEIGHT) {
      //   height = FemUI.MAX_DETAILPAGE_PANELS_HEIGHT;
      // }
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

    int? chartDays = GpPreferences().getIntSync(FemApi.CHART_DAYS_NUMBER, 7);

    dataList ??= await femApi.getFieldData(farmId, field.id, day: chartDays);
    remoteList ??= await femApi.getFieldRemoteChar(farmId, field.id);
    irriList ??= await femApi.getIrrigations(farmId, field.id);
    designList ??= await femApi.getDesigns(farmId, field.id);
    late ExpansionPanel rowsPanel;
    late ExpansionPanel chartPanel;
    late ExpansionPanel plantsPanel;
    late ExpansionPanel designPanel;
    late ExpansionPanel irriPanel;
    late List<ExpansionPanel> panelList = [];
    late bool firstPanel = true;
    int panelCount = 0;
    List<Widget> chartWidgets = [];
    bool? allExpanded =
        await GpPreferences().getBoolean(FemApi.APP_EXPAND_COLLAPSABLE, false);

    bool? allCharts =
        await GpPreferences().getBoolean(FemApi.APP_ALL_CHARTS, false);

    if (dataList!.isNotEmpty || remoteList!.isNotEmpty) {
      List<ChartWidget> charts = [];
      int chartId = 0;

      if (allExpanded!) {
        expansionPanelItemIsOpenList.add(true);
      } else {
        if (firstPanel) {
          firstPanel = false;
          expansionPanelItemIsOpenList.add(true);
        } else {
          expansionPanelItemIsOpenList.add(false);
        }
      }
      if (allCharts!) {
        for (var chartData in dataList!) {
          var chartCont = ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          );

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

        for (var chartData in remoteList!) {
          var chartCont = ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          );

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
        if (charts.isNotEmpty) {
          chartWidgets.add(Row(
            children: charts,
          ));
          charts = [];
        }
      } else {
        for (var chartData in dataList!) {
          charts.add(ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          ));
        }
        for (var chartData in remoteList!) {
          charts.add(ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          ));
        }
        if (charts.isNotEmpty) {
          chartWidgets = [SelectChartWidget(charts)];
        }
      }

      chartPanel = ExpansionPanel(
        headerBuilder: (context, bool isExpanded) {
          return FemUI.getTitle("Charts");
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: chartWidgets,
        ),
        isExpanded: expansionPanelItemIsOpenList[panelCount],
        canTapOnHeader: true,
      );
      panelList.add(chartPanel);
      panelCount += 1;
    }

    if (designList!.isNotEmpty) {
      List<Widget> designWidgets = [];
      if (allExpanded!) {
        expansionPanelItemIsOpenList.add(true);
      } else {
        if (firstPanel) {
          firstPanel = false;
          expansionPanelItemIsOpenList.add(true);
        } else {
          expansionPanelItemIsOpenList.add(false);
        }
      }
      for (var design in designList!) {
        var designCont = DesignWidget(farmId, field, design);
        designWidgets.add(designCont);
      }
      designPanel = ExpansionPanel(
        headerBuilder: (context, bool isExpanded) {
          return FemUI.getTitle("Cultivars");
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: designWidgets,
        ),
        isExpanded: expansionPanelItemIsOpenList[panelCount],
        canTapOnHeader: true,
      );
      panelList.add(designPanel);
      panelCount += 1;
    }

    if (irriList!.isNotEmpty) {
      //List<Widget> rowsList = [];
      List<Widget> irriWidgets = [];
      if (allExpanded!) {
        expansionPanelItemIsOpenList.add(true);
      } else {
        if (firstPanel) {
          firstPanel = false;
          expansionPanelItemIsOpenList.add(true);
        } else {
          expansionPanelItemIsOpenList.add(false);
        }
      }
      for (IrrigationData irri in irriList!) {
        var irriwid = IrrigationWidget(farmId, field, irri);
        irriWidgets.add(irriwid);
      }
      irriPanel = ExpansionPanel(
        headerBuilder: (context, isExpanded) {
          return FemUI.getTitle("Irrigations");
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: irriWidgets,
        ),
        isExpanded: expansionPanelItemIsOpenList[panelCount],
        canTapOnHeader: true,
      );
      panelList.add(irriPanel);
      panelCount += 1;
    }

    if (rows.isNotEmpty) {
      //List<Widget> rowsList = [];
      List<Widget> rowsWidgets = [];
      if (allExpanded!) {
        expansionPanelItemIsOpenList.add(true);
      } else {
        if (firstPanel) {
          firstPanel = false;
          expansionPanelItemIsOpenList.add(true);
        } else {
          expansionPanelItemIsOpenList.add(false);
        }
      }
      for (FieldRow row in rows) {
        var rowwid = RowWidget(farmId, field, row);
        rowsWidgets.add(rowwid);
      }

      rowsPanel = ExpansionPanel(
        headerBuilder: (context, isExpanded) {
          return FemUI.getTitle("Rows");
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: rowsWidgets,
        ),
        isExpanded: expansionPanelItemIsOpenList[panelCount],
        canTapOnHeader: true,
      );
      panelList.add(rowsPanel);
      panelCount += 1;
    }

    if (plants.isNotEmpty) {
      List<Widget> plantsWidgets = [];
      FieldRow? row;
      if (allExpanded!) {
        expansionPanelItemIsOpenList.add(true);
      } else {
        if (firstPanel) {
          firstPanel = false;
          expansionPanelItemIsOpenList.add(true);
        } else {
          expansionPanelItemIsOpenList.add(false);
        }
      }
      for (FieldPlant plant in plants) {
        var plantwid = PlantWidget(farmId, field, plant, row: row);
        plantsWidgets.add(plantwid);
      }
      plantsPanel = ExpansionPanel(
        headerBuilder: (context, isExpanded) {
          return FemUI.getTitle("Plants");
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: plantsWidgets,
        ),
        isExpanded: expansionPanelItemIsOpenList[panelCount],
        canTapOnHeader: true,
      );
      panelList.add(plantsPanel);
      panelCount += 1;
    }

    if (rows.isNotEmpty ||
        dataList!.isNotEmpty ||
        remoteList!.isNotEmpty ||
        plants.isNotEmpty ||
        irriList!.isNotEmpty ||
        designList!.isNotEmpty) {
      ExpansionPanelList expList = ExpansionPanelList(
        children: panelList,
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

class ImageUploadButton extends StatefulWidget {
  final Field field;
  final int farmId;
  const ImageUploadButton(this.farmId, this.field, {Key? key})
      : super(key: key);

  @override
  State<ImageUploadButton> createState() => _ImageUploadButtonState();
}

class _ImageUploadButtonState extends State<ImageUploadButton> {
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();

    if (!_isUploading) {
      return IconButton(
        onPressed: () async {
          _isUploading = true;
          setState(() {});
          if (isDesktop()) {
            _isUploading = false;
            await SmashDialogs.showWarningDialog(context,
                "It is not yet possible to upload images from desktop");
            return;
          }
          // check if the current sensor is available on the server
          RemoteSensor? selectedRemoteSensor = await getSensor(femApi);
          if (selectedRemoteSensor == null) {
            if (mounted) {
              SmashDialogs.showErrorDialog(context,
                  "A sensor for this device could not be created on the server.");
            }
            return;
          }
          RemoteBandData? selectedRemoteBandData;
          String? selectedRemoteBandDataJson = await GpPreferences()
              .getString(FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED, null);
          if (selectedRemoteBandDataJson != null) {
            selectedRemoteBandData = RemoteBandData()
                .populateFromMap(jsonDecode(selectedRemoteBandDataJson));
          }
          if (selectedRemoteBandData == null) {
            _isUploading = false;
            if (mounted) {
              await showWarningDialogPage(context, "Please set the band data",
                  page: const VisualizationSettings());
            }
            return;
          }
          // RemoteSensor? selectedRemoteSensor;
          // String? selectedRemoteSensorJson = await GpPreferences()
          //     .getString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);
          // if (selectedRemoteSensorJson != null) {
          //   selectedRemoteSensor = RemoteSensor()
          //       .populateFromMap(jsonDecode(selectedRemoteSensorJson));
          // }
          // if (selectedRemoteSensor == null) {
          //   _isUploading = false;
          //   if (mounted) {
          //     await showWarningDialogPage(
          //         context, "Please set the type of sensor of your camera",
          //         page: const VisualizationSettings());
          //   }
          //   return;
          // }

          var imagePath = await Camera.loadImageFromGallery();
          if (imagePath != null) {
            // var imageName = FileUtilities.nameFromFile(imagePath, true);
            var imageBytes = ImageUtilities.bytesFromImageFile(imagePath);

            var ts = TimeUtilities.ISO8601_TS_FORMATTER.format(DateTime.now());
            var dataMap = {
              'field_id': widget.field.id,
              'band_id': selectedRemoteBandData.id,
              'sensor_id': selectedRemoteSensor.id,
              'time': ts,
              'image': base64Encode(imageBytes),
            };

            try {
              await femApi!
                  .postFieldImage(dataMap, widget.farmId, widget.field.id);
              _isUploading = false;
            } catch (e) {
              print(e);
              if (!mounted) return;
              await SmashDialogs.showErrorDialog(
                  context, "Could not upload picture to server.");
              _isUploading = false;
            }
          } else {
            _isUploading = false;
            if (!mounted) return;
            await SmashDialogs.showWarningDialog(
                context, "Could not take picture from gallery");
          }
          setState(() {});
        },
        icon: Icon(
          MdiIcons.plusCircleOutline,
          color: FemColors.mainBackground,
          size: 36,
        ),
      );
    } else {
      return const Center(
        child: CircularProgressIndicator(
          backgroundColor: Colors.white,
          color: Colors.red,
        ),
      );
    }
  }

  Future<RemoteSensor?> getSensor(FemApi? femApi) async {
    // check if the current sensor is available on the server
    String? remoteSensorJson =
        await GpPreferences().getString(FemApi.FEMAPI_KEY_REMOTESENSOR, null);
    List<RemoteSensor> remoteSensorList = [];
    if (remoteSensorJson != null) {
      List<dynamic> remoteSensorMapsList = jsonDecode(remoteSensorJson);
      remoteSensorList = remoteSensorMapsList
          .map((e) => RemoteSensor().populateFromMap(e))
          .toList();
    }
    var deviceInfo = Device();
    var deviceId = await deviceInfo.getDeviceId();
    RemoteSensor? selectedRemoteSensor;
    if (remoteSensorList.isNotEmpty) {
      selectedRemoteSensor =
          remoteSensorList.firstWhere((rs) => rs.uid == deviceId);
    }
    if (selectedRemoteSensor == null) {
      var model = await deviceInfo.getModel();
      var name = await deviceInfo.getName();
      var data = {
        // "id": 4,
        "name": model,
        "description": name,
        "uid": deviceId,
        "url": null,
        "farm": widget.farmId
      };
      Map<String, dynamic> error = {};

      try {
        await femApi!.postSensor(data, widget.farmId, error: error);
      } catch (e) {
        print(error['error']);
      }
      remoteSensorList = await femApi!.getRemoteSensors();
      if (remoteSensorList.isNotEmpty) {
        var rmList = remoteSensorList.map((rm) => rm.toMap()).toList();
        String jsonString = jsonEncode(rmList);
        await GpPreferences()
            .setString(FemApi.FEMAPI_KEY_REMOTESENSOR, jsonString);
        if (remoteSensorList.isNotEmpty) {
          selectedRemoteSensor =
              remoteSensorList.firstWhere((rs) => rs.uid == deviceId);
        }
      }
      setState(() {});
    }
    return selectedRemoteSensor;
  }
}
