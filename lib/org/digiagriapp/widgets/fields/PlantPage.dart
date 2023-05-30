// TODO remove this. It has been deprecated by the generic view.

// import 'package:digiagriapp/org/digiagriapp/api/api_connection.dart';
// import 'package:digiagriapp/org/digiagriapp/api/models.dart';
// import 'package:digiagriapp/org/digiagriapp/core/gps_position_plugin.dart';
// import 'package:digiagriapp/org/digiagriapp/core/models.dart';
// import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
// import 'package:digiagriapp/org/digiagriapp/widgets/designs/DesignDataPage.dart';
// import 'package:digiagriapp/org/digiagriapp/widgets/chart_widget.dart';
// import 'package:digiagriapp/org/digiagriapp/widgets/designs/DesignWidgetState.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_map/plugin_api.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
// import 'package:provider/provider.dart';
// import 'package:smashlibs/smashlibs.dart';

// /// Page that shows the field data.
// ///
// /// This includes the map and info parts and the charts available from the
// /// downloaded data.
// class PlantPage extends StatefulWidget {
//   const PlantPage(
//     this.farmId,
//     this.field, {
//     Key? key,
//     required this.plant,
//     this.row, //questo dovrebbe essere opzionale
//   }) : super(key: key);
//   final int farmId;
//   final Field field;
//   final FieldPlant plant;
//   final FieldRow? row;

//   @override
//   State<PlantPage> createState() => _PlantPageState();
// }

// class _PlantPageState extends State<PlantPage> {
//   late bool _isLandscape;
//   late bool _isLargeScreen;
//   List<ChartData>? dataList;
//   List<bool> expansionPanelItemIsOpenList = [true];

//   @override
//   Widget build(BuildContext context) {
//     FemProjectState projectState =
//         Provider.of<FemProjectState>(context, listen: false);
//     _isLandscape = !ScreenUtilities.isPortrait(context);
//     _isLargeScreen = !ScreenUtilities.isLargeScreen(context);

//     Widget? mainWidget;
//     if (projectState.getToken() == null) {
//       mainWidget = Center(
//         child: SmashUI.errorWidget(
//             "Please login to the server in the settings page to use the app."),
//       );
//     } else {
//       mainWidget = FutureBuilder(
//         builder: (context, projectSnap) {
//           if (projectSnap.hasError) {
//             return SmashUI.errorWidget(projectSnap.error.toString());
//           } else if (projectSnap.connectionState == ConnectionState.none ||
//               projectSnap.data == null) {
//             return SmashCircularProgress(label: "Loading data...");
//           }

//           Widget widget = projectSnap.data! as Widget;

//           return SingleChildScrollView(
//             child: widget,
//           );
//         },
//         future: _getPlantData(
//           context,
//           projectState,
//           widget.farmId,
//           widget.field,
//           widget.plant,
//           widget.row,
//         ),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: Padding(
//           padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
//           child: SmashUI.titleText("Details of plant: ${widget.plant.name}",
//               bold: true, color: FemColors.mainBackground),
//         ),
//       ),
//       body: mainWidget,
//     );
//   }

//   /// Get the data from the server for a given [farmId] and [field] and generate
//   /// all widgets from these.
//   Future<Widget> _getPlantData(
//       BuildContext context,
//       FemProjectState projectState,
//       int farmId,
//       Field field,
//       FieldPlant plant,
//       FieldRow? row) async {
//     List<Widget> widgets = [];
//     List<DesignData>? designList;
//     var femApi = projectState.getFemApi();
//     if (femApi == null) {
//       return SmashUI.errorWidget("Unable to connect to the server.");
//     }

//     widgets.add(Padding(
//       padding: const EdgeInsets.all(15.0),
//       child: FemUI.getTitle("Plant: ${plant.name} (${plant.id})"),
//     ));
//     var plantgeom = plant.geom;
//     List<double> wsen = plantgeom.bbox;

//     List<Marker> points = [];
//     final LatLng location =
//         LatLng(plantgeom.coordinates[1], plantgeom.coordinates[0]);
//     final marker = Marker(
//         point: location,
//         builder: (ctx) {
//           return MarkerIcon(Icons.circle, FemColors.mainDanger, 10.0,
//               plant.name, null, FemColors.mainBackground.withAlpha(90));
//         });
//     points.add(marker);

//     var backgroundMap = await FemMaps.getMapFromPreferences();
//     var mapController = MapController();
//     var map = Container(
//       decoration: BoxDecoration(
//           borderRadius: const BorderRadius.all(Radius.circular(5)),
//           border: Border.all(color: FemColors.mainDecorations, width: 2)),
//       child: FlutterMap(
//         mapController: mapController,
//         options: MapOptions(
//             bounds: LatLngBounds(
//                 LatLng(wsen[1], wsen[0]), LatLng(wsen[3], wsen[2])),
//             plugins: [
//               GpsPositionPlugin(),
//             ]),
//         layers: [
//           backgroundMap,
//           MarkerLayerOptions(markers: points),
//           GpsPositionPluginOption(),
//         ],
//       ),
//     );

//     var infoList = [
//       //["Parent Farm", row., MdiIcons.formatTitle],
//       ["Field Name", plant.parentFieldName, MdiIcons.formatTitle],
//     ];
//     if (row?.id != null) {
//       String name = row!.name;
//       infoList.add(['Row name', name, MdiIcons.landRowsVertical]);
//     }

//     infoList.addAll([
//       ["Plant Id", plant.id, MdiIcons.identifier],
//     ]);
//     ListTile? design;
//     if (plant.design is String) {
//       design = ListTile(
//         leading:
//             Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
//         title: FemUI.getListTileTitle(plant.design as String),
//       );
//     } else if (plant.design.isNotEmpty) {
//       List<Widget> widgets = plant.design.map((d) {
//         var id = d['id'];
//         var name = d['text'];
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
//                           builder: (context) => DesignDataPage(
//                                 farmId,
//                                 field,
//                                 id,
//                                 row: row,
//                                 plant: plant,
//                               )));
//                 },
//                 icon: const Icon(MdiIcons.play))
//           ],
//         );
//       }).toList();

//       design = ListTile(
//         leading:
//             Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
//         title: FemUI.getListTileTitle('Cultivars'),
//         subtitle: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: widgets,
//         ),
//       );
//     }

//     var infoTiles = infoList
//         .map((e) => ListTile(
//               leading: Icon(e[2] as IconData,
//                   size: 50, color: FemColors.mainDecorations),
//               title: FemUI.getListTileTitle(e[0] as String),
//               subtitle: FemUI.getListTileText(e[1].toString()),
//             ))
//         .toList();
//     if (design != null) {
//       infoTiles.add(design);
//     }

//     var pad = 5.0;
//     var space = 10.0;
//     var width = ScreenUtilities.getWidth(context);
//     var halfWidth = width / 2 - pad - space;
//     width = width - pad - space;
//     var height = ScreenUtilities.getHeight(context) * 4 / 5 - pad;

//     Container? tabButtons;

//     var infoCard = Container(
//       height: height,
//       width: halfWidth,
//       decoration: BoxDecoration(
//           borderRadius: const BorderRadius.all(Radius.circular(5)),
//           border: Border.all(color: FemColors.mainDecorations, width: 2)),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (tabButtons != null) tabButtons,
//           SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: infoTiles,
//             ),
//           ),
//         ],
//       ),
//     );

//     if (_isLandscape) {
//       // if (height > FemUI.MAX_DETAILPAGE_PANELS_HEIGHT) {
//       //   height = FemUI.MAX_DETAILPAGE_PANELS_HEIGHT;
//       // }
//       widgets.add(Padding(
//         padding: EdgeInsets.only(top: 15, bottom: 25, left: pad, right: pad),
//         child: Row(
//           children: [
//             SizedBox(
//               width: halfWidth,
//               height: height,
//               child: map,
//             ),
//             const SizedBox(width: 20),
//             SizedBox(
//               width: halfWidth,
//               height: height,
//               child: infoCard,
//             ),
//           ],
//         ),
//       ));
//     } else {
//       widgets.add(Padding(
//         padding: EdgeInsets.only(top: 15, bottom: 25, left: pad, right: pad),
//         child: SizedBox(
//           width: width,
//           height: height,
//           child: infoCard,
//         ),
//       ));
//       height = width * 3 / 2;
//       widgets.add(Padding(
//         padding: EdgeInsets.only(top: 15, bottom: 25, left: pad, right: pad),
//         child: SizedBox(
//           width: width,
//           height: height,
//           child: map,
//         ),
//       ));
//     }

//     designList ??= await femApi.getDesigns(farmId, field.id,
//         plantId: plant.id, rowId: row?.id);
//     dataList ??= await femApi.getPlantData(farmId, field.id, row?.id, plant.id);
//     late ExpansionPanel chartPanel;
//     late ExpansionPanel designPanel;
//     List<ExpansionPanel> panelList = [];
//     late bool firstPanel = true;
//     int panelCount = 0;
//     List<Widget> chartWidgets = [];
//     bool? allExpanded =
//         await GpPreferences().getBoolean(FemApi.APP_EXPAND_COLLAPSABLE, false);

//     bool? allCharts =
//         await GpPreferences().getBoolean(FemApi.APP_ALL_CHARTS, false);

//     if (dataList!.isNotEmpty) {
//       List<ChartWidget> charts = [];
//       int chartId = 0;

//       if (allExpanded!) {
//         expansionPanelItemIsOpenList.add(true);
//       } else {
//         if (firstPanel) {
//           firstPanel = false;
//           expansionPanelItemIsOpenList.add(true);
//         } else {
//           expansionPanelItemIsOpenList.add(false);
//         }
//       }
//       if (allCharts!) {
//         for (var chartData in dataList!) {
//           var chartCont = ChartWidget(
//             chartData,
//             key: ValueKey(chartId++),
//           );

//           if (_isLandscape) {
//             charts.add(chartCont);
//             if (charts.length == 2) {
//               chartWidgets.add(Row(
//                 children: charts,
//               ));
//               charts = [];
//             }
//           } else {
//             chartWidgets.add(chartCont);
//           }
//         }

//         if (charts.isNotEmpty) {
//           chartWidgets.add(Row(
//             children: charts,
//           ));
//           charts = [];
//         }
//       } else {
//         for (var chartData in dataList!) {
//           charts.add(ChartWidget(
//             chartData,
//             key: ValueKey(chartId++),
//           ));
//         }

//         if (charts.isNotEmpty) {
//           chartWidgets = [SelectChartWidget(charts)];
//         }
//       }

//       chartPanel = ExpansionPanel(
//         headerBuilder: (context, bool isExpanded) {
//           return FemUI.getTitle("Charts");
//         },
//         body: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: chartWidgets,
//         ),
//         isExpanded: expansionPanelItemIsOpenList[panelCount],
//         canTapOnHeader: true,
//       );
//       panelList.add(chartPanel);
//       panelCount += 1;
//     }

//     if (designList.isNotEmpty) {
//       List<Widget> designWidgets = [];

//       if (allExpanded!) {
//         expansionPanelItemIsOpenList.add(true);
//       } else {
//         if (firstPanel) {
//           firstPanel = false;
//           expansionPanelItemIsOpenList.add(true);
//         } else {
//           expansionPanelItemIsOpenList.add(false);
//         }
//       }
//       for (var design in designList) {
//         var designCont = DesignWidget(
//           farmId,
//           field,
//           design,
//           row: row,
//           plant: plant,
//         );
//         designWidgets.add(designCont);
//       }
//       designPanel = ExpansionPanel(
//         headerBuilder: (context, bool isExpanded) {
//           return FemUI.getTitle("Cultivars");
//         },
//         body: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: designWidgets,
//         ),
//         isExpanded: expansionPanelItemIsOpenList[panelCount],
//         canTapOnHeader: true,
//       );
//       panelList.add(designPanel);
//       panelCount += 1;
//     }

//     if (designList.isNotEmpty) {
//       ExpansionPanelList expList = ExpansionPanelList(
//         children: panelList,
//         expansionCallback: (panelIndex, isExpanded) {
//           setState(() {
//             expansionPanelItemIsOpenList[panelIndex] = !isExpanded;
//           });
//         },
//       );
//       widgets.add(expList);
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       mainAxisSize: MainAxisSize.min,
//       children: widgets,
//     );
//   }
// }
