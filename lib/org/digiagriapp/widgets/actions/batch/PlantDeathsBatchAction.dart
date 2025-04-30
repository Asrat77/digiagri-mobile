import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class PlantDeathsBatchAction extends StatefulWidget {
  const PlantDeathsBatchAction({Key? key}) : super(key: key);

  @override
  PlantDeathsBatchActionState createState() => PlantDeathsBatchActionState();
}

class PlantDeathsBatchActionState extends State<PlantDeathsBatchAction>
    with SingleTickerProviderStateMixin {
  // Add mixin
  List<int> deadPlants = [];
  Map<int, int> plantMaterialMap = {};
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  late FemSelectionState selectionState;
  SmashMapWidget? fmap;
  JTS.Envelope? bounds;
  var subfield;
  final MenuController _menuController = MenuController();
  late TabController _tabController; // Declare TabController

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 2, vsync: this); // Initialize TabController
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    selectionState = Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();

    fields = femApi!
        .getFields(selectionState.farm.id, fieldId: selectionState.field?.id);
    plants = femApi.getPlants(
      selectionState.farm.id,
      selectionState.field?.id,
      subfieldId: selectionState.subfield?.id,
    );
    poles = femApi.getPoles(
      selectionState.farm.id,
      fieldId: selectionState.field?.id,
      subfieldId: selectionState.subfield?.id,
    );
  }

  @override
  void dispose() {
    _tabController.dispose(); // Dispose TabController
    super.dispose();
  }

  // Helper widget for the "Classic" tab's right panel
  Widget _buildClassicPanel(List<FieldPlant> allPlants) {
    if (deadPlants.isEmpty) {
      return Center(
        child: SmashUI.titleText(
          AppLocalizations.of(context)!.clickOnTheLeafIconToReportDeadPlants,
        ),
      );
    }
    return ListView(
      children: deadPlants
          .asMap()
          .map((index, plantId) => MapEntry(
                index,
                Column(
                  children: [
                    ListTile(
                      title: Text(
                          "${allPlants.firstWhere((p) => p.id == plantId).getLabel()} (${allPlants.firstWhere((p) => p.id == plantId).id!})"),
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            deadPlants.remove(plantId);
                            // Also remove from material map if present
                            plantMaterialMap.remove(plantId);
                          });
                        },
                        icon: Icon(Icons.close),
                      ),
                    ),
                    if (index != deadPlants.length - 1) Divider(),
                  ],
                ),
              ))
          .values
          .toList(),
    );
  }

  // Helper widget for the "Materials" tab's right panel
  Widget _buildMaterialsPanel(
      List<FieldPlant> allPlants, Future<List<MaterialData>> materialsFuture) {
    if (deadPlants.isEmpty) {
      return Center(
        child: SmashUI.titleText(
          AppLocalizations.of(context)!.clickOnTheLeafIconToReportDeadPlants,
        ),
      );
    }
    return ListView(
      children: deadPlants
          .asMap()
          .map((index, plantId) => MapEntry(
                index,
                Column(
                  children: [
                    ListTile(
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              "${allPlants.firstWhere((p) => p.id == plantId).getLabel()} (${allPlants.firstWhere((p) => p.id == plantId).id!}) \n ${allPlants.firstWhere((p) => p.id == plantId).activeMaterials}"),
                          SizedBox(height: 8.0),
                          FutureBuilder<List<MaterialData>>(
                              future: materialsFuture, // Use the passed future
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return SmashCircularProgress();
                                }

                                // Find the selected material label or default text
                                String selectedMaterialLabel =
                                    AppLocalizations.of(context)!.noMaterial;
                                if (plantMaterialMap[plantId] != null) {
                                  final selectedMaterial =
                                      snapshot.data!.firstWhere(
                                    (m) => m.id == plantMaterialMap[plantId],
                                    orElse: () => MaterialData()
                                      ..id =
                                          0, // Handle case where material might not be found
                                  );
                                  if (selectedMaterial.id != 0) {
                                    selectedMaterialLabel =
                                        selectedMaterial.getLabel();
                                  }
                                }

                                return MenuAnchor(
                                  // Note: Using a single _menuController for multiple anchors might cause issues.
                                  // Consider creating controllers dynamically or using a different approach if needed.
                                  controller: _menuController,
                                  builder: (context, controller, child) {
                                    return InkWell(
                                      onTap: () {
                                        if (controller.isOpen) {
                                          controller.close();
                                        } else {
                                          controller.open();
                                        }
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12.0, vertical: 8.0),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade400),
                                          borderRadius:
                                              BorderRadius.circular(4.0),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              // Wrap text to prevent overflow
                                              child: Text(
                                                selectedMaterialLabel,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Icon(Icons.arrow_drop_down),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  menuChildren: [
                                    // Constrain the width and height of the dropdown menu
                                    SizedBox(
                                      // Adjust width as needed, consider using LayoutBuilder if more dynamic sizing is required
                                      width: MediaQuery.of(context).size.width *
                                          0.4, // Example width constraint
                                      // Add height constraint if the list can be very long
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.5, // Example height constraint
                                      child: ListView(
                                        // Use ListView for scrolling if content exceeds height
                                        // Make the column scrollable if it overflows
                                        // mainAxisSize: MainAxisSize.min, // Keep this if using Column directly
                                        children: [
                                          ListTile(
                                            title: Text(
                                                AppLocalizations.of(context)!
                                                    .noMaterial),
                                            onTap: () {
                                              setState(() {
                                                plantMaterialMap
                                                    .remove(plantId);
                                              });
                                              // Consider closing the specific menu anchor if using multiple controllers
                                              _menuController.close();
                                            },
                                          ),
                                          ...snapshot.data!.map((material) {
                                            return ListTile(
                                              title: Text(material.getLabel()),
                                              onTap: () {
                                                setState(() {
                                                  plantMaterialMap[plantId] =
                                                      material.id!;
                                                });
                                                // Consider closing the specific menu anchor
                                                _menuController.close();
                                              },
                                            );
                                          }).toList(),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }),
                        ],
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            deadPlants.remove(plantId);
                            // Also remove from material map
                            plantMaterialMap.remove(plantId);
                          });
                        },
                        icon: Icon(Icons.close),
                      ),
                    ),
                    if (index != deadPlants.length - 1) Divider(),
                  ],
                ),
              ))
          .values
          .toList(),
    );
  }

  Future<Widget> _getFieldData(
      BuildContext context,
      FemProjectState projectState,
      Farm farm,
      Field infield,
      List<Field> fields,
      List<FieldPlant> allPlants, // Renamed from plants to avoid conflict
      List<FieldPole> poles) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    Field field = fields.firstWhere((f) => f.id == infield.id);
    var geom;
    if (subfield != null) {
      geom = subfield.geom!;
    } else {
      geom = field.geom!;
    }
    List<double> wsen = geom.bbox;
    var backgroundMap = await FemMaps.getMapFromPreferences();

    final markers = allPlants.map((plant) {
      // Use allPlants here
      var color;
      if (plant.uneven_aged != null && plant.uneven_aged!) {
        color = FemColors.mainDanger;
      } else {
        color = FemColors.mainDecorations;
      }
      return Marker(
        key: ValueKey(plant.id),
        width: 100.0,
        height: 40.0,
        point: LatLng(plant.geom!.coordinates[1], plant.geom!.coordinates[0]),
        child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                if (fmap != null) {
                  bounds = fmap!.getBounds();
                }
                setState(() {
                  if (deadPlants.contains(plant.id)) {
                    deadPlants.remove(plant.id);
                    plantMaterialMap.remove(plant.id); // Remove from map too
                  } else {
                    deadPlants.add(plant.id!);
                  }
                });
              },
              child: Row(
                children: [
                  Container(
                    decoration: new BoxDecoration(
                      color:
                          deadPlants.contains(plant.id) ? color : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    width: 38,
                    height: 38,
                    child: plant.icon != null
                        ? SvgPicture.asset(
                            'assets/plant_icons/${plant.icon}',
                            colorFilter: ColorFilter.mode(
                                deadPlants.contains(plant.id)
                                    ? FemColors.mainBackground
                                    : color,
                                BlendMode.srcIn),
                          )
                        : Icon(
                            MdiIcons.leaf,
                            color: deadPlants.contains(plant.id)
                                ? FemColors.mainBackground
                                : color,
                          ),
                  ),
                  Container(
                    width: 5,
                  ),
                  Text(
                    plant.getLabel(),
                    style: TextStyle(
                      color: deadPlants.contains(plant.id)
                          ? FemColors.mainBackground
                          : FemColors.mainDecorations,
                      backgroundColor: deadPlants.contains(plant.id)
                          ? FemColors.mainDecorations
                          : Colors.white,
                    ),
                  )
                ],
              ),
            )),
      );
    }).toList();

    final pole_markers = poles.map((pole) {
      return Marker(
        width: 100.0,
        height: 40.0,
        point: LatLng(pole.geom!.coordinates[1], pole.geom!.coordinates[0]),
        child: ConstrainedBox(
            constraints: BoxConstraints.tight(const Size(1, 1)),
            child: Container(
                // decoration: new BoxDecoration(
                //   color: Colors.white,
                //   shape: BoxShape.circle,
                // ),
                width: 50,
                height: 50,
                child: Icon(MdiIcons.minusThick, color: Colors.grey))),
      );
    }).toList();

    // Fetch materials once
    final materialsFuture = femApi.getMaterials(
      selectionState.farm.id,
      selectionState.field?.id,
      subfieldId: selectionState.subfield?.id,
    );
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    fmap = SmashMapWidget(key: UniqueKey());
    if (bounds != null) {
      fmap!.setInitParameters(
        maxZoom: 25,
        initBounds: bounds,
        canRotate: mapRotation!,
      );
    } else {
      fmap!.setInitParameters(
        maxZoom: 25,
        initBounds: JTS.Envelope.fromCoordinates(
            JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
      );
    }
    fmap!.addPostLayer(backgroundMap);
    fmap!.addPostLayer(GpsPositionLayer());
    fmap!.addPostLayer(
        MarkerLayer(key: ValueKey("FEM_PLANTS_LAYER"), markers: markers));
    fmap!.addPostLayer(
        MarkerLayer(key: ValueKey("FEM_POLE_LAYER"), markers: pole_markers));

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
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(5)),
                        border: Border.all(
                            color: FemColors.mainDecorations, width: 2)),
                    child: fmap,
                  ),
                ),
              ),
              // Use AnimatedBuilder to switch panels based on tab
              Expanded(
                flex: 1,
                child: AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, child) {
                    // Pass allPlants and materialsFuture to the panel builders
                    if (_tabController.index == 0) {
                      return _buildClassicPanel(allPlants);
                    } else {
                      return _buildMaterialsPanel(allPlants, materialsFuture);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();

    return Scaffold(
        appBar: AppBar(
          title: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Icon(
                  MdiIcons.playlistRemove,
                  color: FemColors.mainBackground,
                ),
              ),
              Expanded(
                  child: Text(AppLocalizations.of(context)!.reportPlantDeaths)),
              Visibility(
                  visible: deadPlants.isNotEmpty,
                  child: IconButton(
                      tooltip: AppLocalizations.of(context)!.reportPlantDeaths,
                      onPressed: () {
                        femApi!
                            .deletePlants(selectionState.farm.id!, deadPlants,
                                plantMaterialMap)
                            .then((response) {
                          setState(() {
                            deadPlants.clear();
                          });
                          if (response.statusCode == 200) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!
                                      .plantsSuccessfullyDeleted,
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppLocalizations.of(context)!
                                    .anErrorOccurred),
                                backgroundColor: Colors.red,
                              ),
                            );
                            SmashDialogs.showToast(
                              context,
                              AppLocalizations.of(context)!.anErrorOccurred,
                            );
                          }
                        });
                      },
                      icon: Icon(MdiIcons.leafOff)))
            ],
          ),
          // Add the TabBar here
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(
                  text: AppLocalizations.of(context)!
                      .labelClassic), // Assuming you have this localization
              Tab(
                  text: AppLocalizations.of(context)!
                      .labelMaterials), // Assuming you have this localization
            ],
          ),
        ),
        // The body now uses TabBarView implicitly via the FutureBuilder structure
        // and the AnimatedBuilder within _getFieldData handles the view switching.
        body: FutureBuilder<List>(
          future: Future.wait([fields, plants, poles]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return SmashCircularProgress(
                  label: AppLocalizations.of(context)!.loadingData);
            }
            if (snapshot.hasError) {
              // Added error handling for initial data fetch
              return SmashUI.errorWidget(snapshot.error.toString());
            }

            // Pass the fetched data to _getFieldData
            List<Field> fetchedFields = snapshot.data![0] as List<Field>;
            List<FieldPlant> fetchedPlants =
                snapshot.data![1] as List<FieldPlant>;
            List<FieldPole> fetchedPoles = snapshot.data![2] as List<FieldPole>;

            // This inner FutureBuilder now builds the map and panels
            return FutureBuilder<Widget>(
              future: _getFieldData(
                  context,
                  projectState,
                  selectionState.farm,
                  selectionState.field!,
                  fetchedFields, // Pass fetched data
                  fetchedPlants, // Pass fetched data
                  fetchedPoles), // Pass fetched data
              builder: (context, widgetSnapshot) {
                // Renamed inner snapshot
                if (widgetSnapshot.connectionState == ConnectionState.waiting) {
                  return SmashCircularProgress(
                      label: AppLocalizations.of(context)!
                          .loadingMap); // Loading indicator while map/panels build
                }
                if (widgetSnapshot.hasError) {
                  return SmashUI.errorWidget(widgetSnapshot.error.toString());
                }
                if (!widgetSnapshot.hasData) {
                  // Should ideally not happen if future resolves correctly, but handle just in case
                  return SmashUI.errorWidget(
                      AppLocalizations.of(context)!.errorBuildingView);
                }

                return widgetSnapshot
                    .data!; // Display the built widget (map + panels)
              },
            );
          },
        ));
  }
}
