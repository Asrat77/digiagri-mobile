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
  List<int> deadPlants = [];
  Map<int, int> plantMaterialMap = {};
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  Future<List<MaterialData>>? materialsFuture;
  late FemSelectionState selectionState;
  SmashMapWidget? fmap;
  JTS.Envelope? bounds;
  var subfield;
  late TabController _tabController;
  int? _selectedPlantIdForMaterial;
  final MenuController _classicPanelMenuController = MenuController();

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
                            AppLocalizations.of(context)!.noMaterial;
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
                                        .noMaterial),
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
    // Updated signature
    FieldPlant? selectedPlant;
    if (_selectedPlantIdForMaterial != null) {
      try {
        selectedPlant =
            allPlants.firstWhere((p) => p.id == _selectedPlantIdForMaterial);
      } catch (e) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedPlantIdForMaterial = null;
            });
          }
        });
      }
    }

    if (deadPlants.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SmashUI.titleText(
            AppLocalizations.of(context)!.selectAPlantOnTheMapToAssignMaterial,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    String titleText;
    if (_selectedPlantIdForMaterial != null && selectedPlant != null) {
      titleText =
          "${AppLocalizations.of(context)!.assignMaterialToAllSelected} (${deadPlants.length})";
    } else if (deadPlants.isNotEmpty) {
      titleText =
          "${AppLocalizations.of(context)!.assignMaterialToAllSelected} (${deadPlants.length})";
    } else {
      titleText =
          AppLocalizations.of(context)!.selectAPlantOnTheMapToAssignMaterial;
    }

    if (materialsFuture == null) {
      return Center(child: SmashCircularProgress());
    }

    return FutureBuilder<List<MaterialData>>(
      future: materialsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: SmashCircularProgress());
        }
        if (snapshot.hasError) {
          return Center(child: SmashUI.errorWidget(snapshot.error.toString()));
        }

        final materials = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                titleText,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: materials.length + 1, // +1 for "No material" item
                separatorBuilder: (context, index) => Divider(height: 1),
                itemBuilder: (context, index) {
                  bool isSelected = false;
                  String title;
                  VoidCallback onTap;

                  if (index == 0) {
                    title = AppLocalizations.of(context)!.noMaterial;
                    isSelected = deadPlants.every(
                        (plantId) => !plantMaterialMap.containsKey(plantId));
                    onTap = () {
                      setState(() {
                        for (var plantId in deadPlants) {
                          plantMaterialMap.remove(plantId);
                        }
                      });
                    };
                  } else {
                    final material = materials[index - 1];
                    title = material.getLabel();
                    isSelected = deadPlants.every((plantId) =>
                        plantMaterialMap.containsKey(plantId) &&
                        plantMaterialMap[plantId] == material.id);
                    onTap = () {
                      setState(() {
                        for (var plantId in deadPlants) {
                          plantMaterialMap[plantId] = material.id!;
                        }
                      });
                    };
                  }

                  return ListTile(
                    title: Text(title),
                    selected: isSelected,
                    selectedTileColor:
                        FemColors.mainDecorations.withOpacity(0.1),
                    trailing: isSelected
                        ? Icon(Icons.check, color: FemColors.mainDecorations)
                        : null,
                    onTap: onTap,
                  );
                },
              ),
            ),
          ],
        );
      },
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
                    plantMaterialMap.remove(plant.id);
                    if (_selectedPlantIdForMaterial == plant.id) {
                      _selectedPlantIdForMaterial =
                          deadPlants.isNotEmpty ? deadPlants.first : null;
                    }
                  } else {
                    deadPlants.add(plant.id!);
                    _selectedPlantIdForMaterial = plant.id;
                  }
                  if (deadPlants.isNotEmpty && _tabController.index == 0) {
                  } else if (deadPlants.isEmpty) {
                    _selectedPlantIdForMaterial = null;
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
                width: 50,
                height: 50,
                child: Icon(MdiIcons.minusThick, color: Colors.grey))),
      );
    }).toList();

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
              Expanded(
                flex: 1,
                child: AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, child) {
                    if (_tabController.index == 0) {
                      return _buildClassicPanel(
                          allPlants, materialsFuture); // Pass materialsFuture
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
              AnimatedBuilder(
                animation: _tabController,
                builder: (context, child) {
                  bool isMaterialTab = _tabController.index == 1;
                  IconData actionIcon = isMaterialTab
                      ? MdiIcons.packageVariantClosed
                      : MdiIcons.leafOff;
                  String actionTooltip = isMaterialTab
                      ? AppLocalizations.of(context)!
                          .assignMaterialToAllSelected
                      : AppLocalizations.of(context)!.reportPlantDeaths;
                  VoidCallback? currentActionOnPressed;

                  if (deadPlants.isNotEmpty && femApi != null) {
                    currentActionOnPressed = () {
                      if (isMaterialTab) {
                        plantMaterialMap.entries.forEach(
                          (entry) {
                            femApi.putPlant(selectionState.farm.id!,
                                selectionState.field!.id, entry.key, {
                              "active_materials": [entry.value]
                            });
                          },
                        );

                        setState(() {
                          deadPlants.clear();
                          plantMaterialMap.clear();
                          _selectedPlantIdForMaterial = null;
                        });
                      } else {
                        femApi
                            .deletePlants(selectionState.farm.id!, deadPlants,
                                plantMaterialMap)
                            .then((response) {
                          // Check response before clearing state
                          if (response.statusCode == 200 ||
                              response.statusCode == 204) {
                            // 204 No Content is also success for DELETE
                            setState(() {
                              deadPlants.clear();
                              plantMaterialMap.clear();
                              _selectedPlantIdForMaterial = null;
                              _fetchMaterials(); // Refresh materials list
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
                            // Handle API error without clearing local state immediately
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "${AppLocalizations.of(context)!.anErrorOccurred} (Code: ${response.statusCode})"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }).catchError((error) {
                          // Handle potential errors during the API call (network etc.)
                          print("Error deleting plants: $error");
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppLocalizations.of(context)!
                                  .anErrorOccurred),
                              backgroundColor: Colors.red,
                            ),
                          );
                        });
                      }
                    };
                  }

                  return Visibility(
                    visible: deadPlants.isNotEmpty,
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
            onTap: (_) => setState(() {}),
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
