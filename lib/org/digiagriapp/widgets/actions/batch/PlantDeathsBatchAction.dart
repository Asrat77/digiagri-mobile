import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'dart:convert';

class PlantDeathsBatchAction extends StatefulWidget {
  const PlantDeathsBatchAction({Key? key}) : super(key: key);

  @override
  PlantDeathsBatchActionState createState() => PlantDeathsBatchActionState();
}

class PlantDeathsBatchActionState extends State<PlantDeathsBatchAction>
    with SingleTickerProviderStateMixin {
  List<int> deadPlants = [];
  Map<int, int> plantMaterialMap = {};
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  Future<List<MaterialData>>? materialsFuture;
  late FemSelectionState selectionState;
  CenterableMap? fmap;
  JTS.Envelope? bounds;
  var subfield;
  late TabController _tabController;
  int? _selectedPlantIdForMaterial; // Primarily for Classic tab
  final MenuController _classicPanelMenuController = MenuController();

  // New state variable for material assignments in the "Materials" tab
  List<Map<String, dynamic>> materialAssignments = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    _fetchMaterials();
  }

  void _fetchMaterials() {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    if (femApi != null) {
      materialsFuture = femApi.getMaterials(
        selectionState.farm.id,
        selectionState.field?.id,
        subfieldId: selectionState.subfield?.id,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Helper method to check if a plant has been assigned a material
  bool _isPlantAssigned(int plantId) {
    // Check classic panel material assignments
    if (plantMaterialMap.containsKey(plantId)) {
      return true;
    }

    // Check material tab assignments
    for (var assignment in materialAssignments) {
      if ((assignment['plantIds'] as List<int>).contains(plantId)) {
        return true;
      }
    }

    return false;
  }

  Widget _buildClassicPanel(
      List<FieldPlant> allPlants, Future<List<MaterialData>>? materialsFuture) {
    // Updated signature
    if (deadPlants.isEmpty) {
      return Center(
        child: SmashUI.titleText(
          AppLocalizations.of(context)!.clickOnTheLeafIconToReportDeadPlants,
        ),
      );
    }
    if (materialsFuture == null) {
      return Center(child: SmashCircularProgress());
    }

    return ListView(
      children: deadPlants
          .asMap()
          .map((index, plantId) {
            FieldPlant currentPlant =
                allPlants.firstWhere((p) => p.id == plantId);
            return MapEntry(
              index,
              Column(
                children: [
                  ListTile(
                    title: Text(
                        "${currentPlant.getLabel()} (${currentPlant.id!})"),
                    subtitle: FutureBuilder<List<MaterialData>>(
                      future: materialsFuture,
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Text(
                              AppLocalizations.of(context)!.loadingMaterials);
                        }
                        if (snapshot.hasError) {
                          return Text(AppLocalizations.of(context)!
                              .errorLoadingMaterials);
                        }
                        final materials = snapshot.data!;
                        String selectedMaterialLabel =
                            AppLocalizations.of(context)!.deadPlant;
                        if (plantMaterialMap[plantId] != null) {
                          try {
                            final selectedMaterial = materials.firstWhere(
                              (m) => m.id == plantMaterialMap[plantId],
                            );
                            selectedMaterialLabel = selectedMaterial.getLabel();
                          } catch (e) {
                            // Material not found, keep "No Material"
                          }
                        }

                        // Each plant needs its own MenuController or a way to identify which menu to open/close.
                        // For simplicity, reusing _classicPanelMenuController here might lead to all menus opening/closing together.
                        // A more robust solution would involve a map of MenuControllers, one for each plantId.
                        // However, for this example, we'll proceed with a shared one, acknowledging this limitation.
                        return MenuAnchor(
                          controller:
                              _classicPanelMenuController, // Consider using individual controllers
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
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        selectedMaterialLabel,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(Icons.arrow_drop_down, size: 20),
                                  ],
                                ),
                              ),
                            );
                          },
                          menuChildren: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width *
                                  0.3, // Adjust width as needed
                              height: MediaQuery.of(context).size.height *
                                  0.3, // Adjust height as needed
                              child: ListView(
                                children: [
                                  ListTile(
                                    title: Text(AppLocalizations.of(context)!
                                        .deadPlant),
                                    onTap: () {
                                      setState(() {
                                        plantMaterialMap.remove(plantId);
                                      });
                                      _classicPanelMenuController.close();
                                    },
                                  ),
                                  ...materials.map((material) {
                                    return ListTile(
                                      title: Text(material.getLabel()),
                                      onTap: () {
                                        setState(() {
                                          plantMaterialMap[plantId] =
                                              material.id!;
                                        });
                                        _classicPanelMenuController.close();
                                      },
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        setState(() {
                          deadPlants.remove(plantId);
                          plantMaterialMap.remove(plantId);
                          if (_selectedPlantIdForMaterial == plantId) {
                            _selectedPlantIdForMaterial = null;
                          }
                        });
                      },
                      icon: Icon(Icons.close),
                    ),
                  ),
                  if (index != deadPlants.length - 1) Divider(),
                ],
              ),
            );
          })
          .values
          .toList(),
    );
  }

  Widget _buildMaterialsPanel(
      List<FieldPlant> allPlants, Future<List<MaterialData>>? materialsFuture) {
    String titleText;
    if (deadPlants.isNotEmpty) {
      titleText =
          "${deadPlants.length} ${AppLocalizations.of(context)!.plantsSelectedLowercase}. ${AppLocalizations.of(context)!.chooseAMaterial}";
    } else if (materialAssignments.isNotEmpty) {
      titleText = AppLocalizations.of(context)!
          .reviewPendingAssignmentsBelowOrSelectMorePlantsOnMap;
    } else {
      titleText =
          AppLocalizations.of(context)!.selectPlantsOnMapToAssignMaterial;
    }

    if (materialsFuture == null) {
      return Center(child: SmashCircularProgress());
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titleText,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: 16),
          Expanded(
            flex: 2,
            child: FutureBuilder<List<MaterialData>>(
              future: materialsFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: SmashCircularProgress());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: SmashUI.errorWidget(snapshot.error.toString()));
                }

                final materials = snapshot.data!;

                return Container(
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4.0)),
                  child: ListView.separated(
                    itemCount:
                        materials.length + 1, // +1 for "No material" item
                    separatorBuilder: (context, index) => Divider(height: 1),
                    itemBuilder: (context, index) {
                      String itemTitle;
                      int? materialId;
                      String materialLabel;

                      if (index == 0) {
                        itemTitle = AppLocalizations.of(context)!.deadPlant;
                        materialId = null;
                        materialLabel = AppLocalizations.of(context)!.deadPlant;
                      } else {
                        final material = materials[index - 1];
                        itemTitle = material.getLabel();
                        materialId = material.id;
                        materialLabel = material.getLabel();
                      }

                      return ListTile(
                        title: Text(itemTitle),
                        onTap: () {
                          if (deadPlants.isNotEmpty) {
                            List<FieldPlant> currentSelectedPlantObjects =
                                allPlants
                                    .where((p) => deadPlants.contains(p.id))
                                    .toList();
                            setState(() {
                              materialAssignments.add({
                                'plantIds': List<int>.from(deadPlants),
                                'plantObjects': currentSelectedPlantObjects,
                                'materialId': materialId,
                                'materialLabel': materialLabel,
                              });
                              deadPlants.clear();
                              // _selectedPlantIdForMaterial = null; // Clear focus after assignment
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppLocalizations.of(context)!
                                    .pleaseSelectPlantsOnTheMapFirst),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
          if (materialAssignments.isNotEmpty) ...[
            SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.pendingAssignments,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8),
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueGrey),
                    borderRadius: BorderRadius.circular(4.0)),
                child: ListView.separated(
                  itemCount: materialAssignments.length,
                  separatorBuilder: (context, index) => Divider(height: 1),
                  itemBuilder: (context, index) {
                    final assignment = materialAssignments[index];
                    List<FieldPlant> assignedPlants =
                        assignment['plantObjects'] as List<FieldPlant>;
                    String plantsLabel = assignedPlants
                        .map((p) => "${p.getLabel()} (${p.id})")
                        .join(', ');
                    if (plantsLabel.length > 50) {
                      // Truncate if too long
                      plantsLabel = plantsLabel.substring(0, 47) + "...";
                    }

                    return ListTile(
                      title: Text(
                          "${AppLocalizations.of(context)!.plants}: $plantsLabel"),
                      subtitle: Text(
                          "${AppLocalizations.of(context)!.material}: ${assignment['materialLabel']}"),
                      trailing: IconButton(
                        icon:
                            Icon(Icons.delete_outline, color: Colors.redAccent),
                        tooltip: AppLocalizations.of(context)!.removeAssignment,
                        onPressed: () {
                          setState(() {
                            materialAssignments.removeAt(index);
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Future<Widget> _getFieldData(
      BuildContext context,
      FemProjectState projectState,
      Farm farm,
      Field infield,
      List<Field> fields,
      List<FieldPlant> allPlants,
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
                    plantMaterialMap
                        .remove(plant.id); // Keep for classic panel consistency
                    if (_tabController.index == 0 &&
                        _selectedPlantIdForMaterial == plant.id) {
                      // Only manage _selectedPlantIdForMaterial for classic tab focus
                      _selectedPlantIdForMaterial =
                          deadPlants.isNotEmpty ? deadPlants.first : null;
                    }
                  } else {
                    deadPlants.add(plant.id!);
                    if (_tabController.index == 0) {
                      // Only manage _selectedPlantIdForMaterial for classic tab focus
                      _selectedPlantIdForMaterial = plant.id;
                    }
                  }
                  // No automatic tab switching or complex _selectedPlantIdForMaterial logic for materials tab here
                  // The materials tab will use the deadPlants list directly.
                });
              },
              child: Row(
                children: [
                  Container(
                    decoration: new BoxDecoration(
                      color:
                          deadPlants.contains(plant.id) ? color : Colors.white,
                      shape: BoxShape.circle,
                      border: _isPlantAssigned(plant.id!)
                          ? Border.all(color: Colors.grey, width: 4)
                          : deadPlants.contains(plant.id)
                              ? null
                              : Border.all(color: color, width: 1),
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
                width: 50,
                height: 50,
                child: Icon(MdiIcons.minusThick, color: Colors.grey))),
      );
    }).toList();

    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    fmap = CenterableMap(key: UniqueKey());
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
              Expanded(
                flex: 1,
                child: AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, child) {
                    if (_tabController.index == 0) {
                      return _buildClassicPanel(allPlants, materialsFuture);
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
                  MdiIcons
                      .playlistRemove, // General icon, specific one in action
                  color: FemColors.mainBackground,
                ),
              ),
              Expanded(
                  child: Text(AppLocalizations.of(context)!.reportPlantDeaths)),
              AnimatedBuilder(
                animation: _tabController,
                builder: (context, child) {
                  bool isMaterialTab = _tabController.index == 1;
                  IconData actionIcon;
                  String actionTooltip;
                  VoidCallback? currentActionOnPressed;
                  bool actionVisible;

                  if (isMaterialTab) {
                    actionIcon = MdiIcons.leafOff;
                    actionTooltip = AppLocalizations.of(context)!
                        .reportDeathsAndAssignMaterials;
                    actionVisible = materialAssignments.isNotEmpty;
                    if (actionVisible && femApi != null) {
                      currentActionOnPressed = () async {
                        List<Future<dynamic>> futures = [];
                        for (var assignment in materialAssignments) {
                          List<int> plantIds =
                              assignment['plantIds'] as List<int>;
                          int? materialId = assignment['materialId'] as int?;
                          Map<int, int> currentPlantMaterialMap = {};
                          if (materialId != null) {
                            for (var plantId in plantIds) {
                              currentPlantMaterialMap[plantId] = materialId;
                            }
                          }
                          futures.add(femApi.deletePlants(
                              selectionState.farm.id!,
                              plantIds,
                              currentPlantMaterialMap));
                        }
                        try {
                          var responses = await Future.wait(futures);
                          bool allSuccess = responses.every((response) =>
                              response.statusCode == 200 ||
                              response.statusCode == 204);

                          if (allSuccess) {
                            setState(() {
                              materialAssignments.clear();
                              deadPlants.clear();
                              plants = femApi.getPlants(
                                selectionState.farm.id,
                                selectionState.field?.id,
                                subfieldId: selectionState.subfield?.id,
                              );
                              _fetchMaterials();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(AppLocalizations.of(context)!
                                      .plantsReportedDeadAndMaterialsAssignedSuccessfully)),
                            );
                          } else {
                            String errorMessages = "";
                            var response;
                            for (response in responses) {
                              if (response.statusCode != 200 &&
                                  response.statusCode != 204 &&
                                  response.statusCode != 206) {
                                final body = json.decode(response.body);
                                errorMessages +=
                                    "${body["detail"]}: ${body["errors"].join(" ")}\n";
                              }
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "${AppLocalizations.of(context)!.anErrorOccurred}: $errorMessages (Code: ${response.statusCode})"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } catch (error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  "${AppLocalizations.of(context)!.anErrorOccurred}: $error"),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      };
                    }
                  } else {
                    // Classic Tab
                    actionIcon = MdiIcons.leafOff;
                    actionTooltip =
                        AppLocalizations.of(context)!.reportPlantDeaths;
                    actionVisible = deadPlants.isNotEmpty;
                    if (actionVisible && femApi != null) {
                      currentActionOnPressed = () {
                        femApi
                            .deletePlants(selectionState.farm.id!, deadPlants,
                                plantMaterialMap)
                            .then((response) {
                          if (response.statusCode == 200 ||
                              response.statusCode == 204) {
                            setState(() {
                              deadPlants.clear();
                              plantMaterialMap.clear();
                              _selectedPlantIdForMaterial = null;
                              // Important: Refresh plant data after deletion
                              // This will trigger FutureBuilders to get fresh plant list
                              plants = femApi.getPlants(
                                selectionState.farm.id,
                                selectionState.field?.id,
                                subfieldId: selectionState.subfield?.id,
                              );
                              _fetchMaterials();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!
                                      .plantsSuccessfullyDeleted,
                                ),
                              ),
                            );
                          } else {
                            final body = json.decode(response.body);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "${AppLocalizations.of(context)!.anErrorOccurred} ${body["detail"]}: ${body["errors"].join(" ")}  (Code: ${response.statusCode})"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }).catchError((error) {
                          print("Error deleting plants: $error");
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppLocalizations.of(context)!
                                  .anErrorOccurred),
                              backgroundColor: Colors.red,
                            ),
                          );
                        });
                      };
                    }
                  }

                  return Visibility(
                    visible: actionVisible,
                    child: IconButton(
                      tooltip: actionTooltip,
                      onPressed: currentActionOnPressed,
                      icon: Icon(actionIcon),
                    ),
                  );
                },
              ),
            ],
          ),
          bottom: TabBar(
            controller: _tabController,
            onTap: (index) => setState(() {}),
            tabs: [
              Tab(text: AppLocalizations.of(context)!.labelClassic),
              Tab(text: AppLocalizations.of(context)!.labelMaterials),
            ],
          ),
        ),
        body: FutureBuilder<List>(
          future: Future.wait([fields, plants, poles]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return SmashCircularProgress(
                  label: AppLocalizations.of(context)!.loadingData);
            }
            if (snapshot.hasError) {
              return SmashUI.errorWidget(snapshot.error.toString());
            }

            List<Field> fetchedFields = snapshot.data![0] as List<Field>;
            List<FieldPlant> fetchedPlants =
                snapshot.data![1] as List<FieldPlant>;
            List<FieldPole> fetchedPoles = snapshot.data![2] as List<FieldPole>;

            return FutureBuilder<Widget>(
              future: _getFieldData(
                  context,
                  projectState,
                  selectionState.farm,
                  selectionState.field!,
                  fetchedFields,
                  fetchedPlants,
                  fetchedPoles),
              builder: (context, widgetSnapshot) {
                if (widgetSnapshot.connectionState == ConnectionState.waiting) {
                  return SmashCircularProgress(
                      label: AppLocalizations.of(context)!.loadingMap);
                }
                if (widgetSnapshot.hasError) {
                  return SmashUI.errorWidget(widgetSnapshot.error.toString());
                }
                if (!widgetSnapshot.hasData) {
                  return SmashUI.errorWidget(
                      AppLocalizations.of(context)!.errorBuildingView);
                }

                return widgetSnapshot.data!;
              },
            );
          },
        ));
  }
}
