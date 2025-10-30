import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/functions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/PlantsOnMapViewer.dart';

/// Base class for plant batch action widgets that provides common functionality
/// for plant selection, map display, and data management.
abstract class PlantBatchActionBase extends StatefulWidget {
  const PlantBatchActionBase({Key? key}) : super(key: key);
}

/// Base state class that handles common plant batch action functionality
abstract class PlantBatchActionBaseState<T extends PlantBatchActionBase>
    extends State<T> {
  List<int> selectedPlants = [];
  List<int> allSelectedRows = [];
  List<int> selectedRows = [];
  int plantCount = 0;
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  CenterableMap? fmap;
  JTS.Envelope? bounds;
  var subfield;
  bool _isLoading = false;
  String _selectedColoringCriteria = "None";
  final Map<String, Color> _criteriaColorMap = {};
  bool _isLegendVisible = false;
  bool _isSelectionPanelVisible = true;

  /// Whether the widget is currently loading
  bool get isLoading => _isLoading;

  /// Whether the selection panel is visible
  bool get isSelectionPanelVisible => _isSelectionPanelVisible;

  /// Set the loading state
  void setLoading(bool loading) {
    if (mounted) {
      setState(() {
        _isLoading = loading;
      });
    }
  }

  /// Toggle the selection panel visibility
  void toggleSelectionPanelVisibility() {
    if (mounted) {
      setState(() {
        _isSelectionPanelVisible = !_isSelectionPanelVisible;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  /// Initialize the common data futures
  void _initializeData() {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi != null) {
      fields = femApi.getFields(selectionState.farm.id,
          fieldId: selectionState.field?.id);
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
      subfield = selectionState.subfield;
    }
  }

  /// Toggle plant selection
  void togglePlantSelection(FieldPlant plant) {
    if (fmap != null) {
      bounds = fmap!.getBounds();
    }
    setState(() {
      if (selectedPlants.contains(plant.id)) {
        selectedPlants.remove(plant.id);
        allSelectedRows.remove(plant.parentRowName!);
        if (!allSelectedRows.contains(plant.parentRowName)) {
          selectedRows.remove(plant.parentRowName!);
        }
        plantCount--;
      } else {
        selectedPlants.add(plant.id!);
        allSelectedRows.add(plant.parentRowName!);
        if (!selectedRows.contains(plant.parentRowName)) {
          selectedRows.add(plant.parentRowName!);
        }
        plantCount++;
      }
    });
  }

  /// Remove a plant from selection
  void removePlantFromSelection(int plantId) {
    setState(() {
      selectedPlants.remove(plantId);
      plantCount--;
    });
  }

  /// Create plant markers for the map
  List<Marker> createPlantMarkers(List<FieldPlant> plants) {
    return plants.map((plant) {
      Color backgroundColor;
      final foregroundColor = plant.uneven_aged != null && plant.uneven_aged!
          ? FemColors.mainDanger
          : FemColors.mainDecorations;

      if (selectedPlants.contains(plant.id)) {
        backgroundColor = foregroundColor;
      } else {
        switch (_selectedColoringCriteria) {
          case "Thesis":
            final thesisName = plant.thesisName;
            backgroundColor = (thesisName == null || thesisName.isEmpty)
                ? Colors.white
                : getColorForCriteria(thesisName, _criteriaColorMap);
            break;
          case "Material":
            final materialName = plant.activeMaterials?.isNotEmpty ?? false
                ? plant.activeMaterials!.first
                : "Unknown Material";
            backgroundColor = (materialName == "Unknown Material")
                ? Colors.white
                : getColorForCriteria(materialName, _criteriaColorMap);
            break;
          case "None":
          default:
            backgroundColor = Colors.white;
            break;
        }
      }

      return Marker(
        key: ValueKey(plant.id),
        width: 100.0,
        height: 40.0,
        point: LatLng(plant.geom!.coordinates[1], plant.geom!.coordinates[0]),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => togglePlantSelection(plant),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    shape: BoxShape.circle,
                  ),
                  width: 38,
                  height: 38,
                  child: plant.icon != null
                      ? SvgPicture.asset(
                          'assets/plant_icons/${plant.icon}',
                          colorFilter: ColorFilter.mode(
                              selectedPlants.contains(plant.id)
                                  ? FemColors.mainBackground
                                  : foregroundColor,
                              BlendMode.srcIn),
                        )
                      : Icon(
                          MdiIcons.leaf,
                          color: selectedPlants.contains(plant.id)
                              ? FemColors.mainBackground
                              : foregroundColor,
                        ),
                ),
                const SizedBox(width: 5),
                Text(
                  plant.getLabel(),
                  style: TextStyle(
                    color: selectedPlants.contains(plant.id)
                        ? FemColors.mainBackground
                        : foregroundColor,
                    backgroundColor: selectedPlants.contains(plant.id)
                        ? foregroundColor
                        : Colors.white,
                  ),
                )
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  /// Create pole markers for the map
  List<Marker> createPoleMarkers(List<FieldPole> poles) {
    return poles.map((pole) {
      return Marker(
        width: 100.0,
        height: 40.0,
        point: LatLng(pole.geom!.coordinates[1], pole.geom!.coordinates[0]),
        child: ConstrainedBox(
          constraints: BoxConstraints.tight(const Size(1, 1)),
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(MdiIcons.minusThick, color: Colors.grey),
          ),
        ),
      );
    }).toList();
  }

  /// Build the map widget with field data
  Future<Widget> buildFieldMap(
    BuildContext context,
    FemProjectState projectState,
    Farm farm,
    Field infield,
    List<Field> fields,
    List<FieldPlant> plants,
    List<FieldPole> poles,
  ) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    Field field = fields.firstWhere((f) => f.id == infield.id);
    var geom = subfield?.geom ?? field.geom!;
    List<double> wsen = geom.bbox;
    var backgroundMap = await FemMaps.getMapFromPreferences();
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    fmap = CenterableMap(key: UniqueKey());

    if (bounds != null) {
      fmap!.setInitParameters(
        maxZoom: 25,
        initBounds: bounds,
      );
    } else {
      fmap!.setInitParameters(
        maxZoom: 25,
        initBounds: JTS.Envelope.fromCoordinates(
            JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
        canRotate: mapRotation!,
      );
    }

    fmap!.addPostLayer(backgroundMap);
    fmap!.addPostLayer(GpsPositionLayer());

    // Build UI with PlantsOnMapViewer on the left and selection panel on the right
    final mapViewer = PlantsOnMapViewer(
      fmap: fmap!,
      femApi: femApi,
      farm: farm,
      field: field,
      subfield: subfield,
      allPlants: true,
      showRowSelector: true,
      selectedPlantIds: selectedPlants.toSet(),
      onPlantTap: (plant) {
        togglePlantSelection(plant);
      },
    );

    return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Stack(children: [
          Positioned.fill(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          flex: _isSelectionPanelVisible ? 1 : 2,
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: _isSelectionPanelVisible ? 5.0 : 0.0),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(5)),
                                border: Border.all(
                                    color: FemColors.mainDecorations, width: 2),
                              ),
                              child: mapViewer,
                            ),
                          ),
                        ),
                        if (_isSelectionPanelVisible)
                          buildSelectionPanel(plants),
                      ],
                    ),
                  ),
                ),
                if (plantCount > 0)
                  Expanded(
                      flex: 0,
                      child: Center(
                          child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                              padding: const EdgeInsets.all(1.0),
                              child: Center(
                                  child: SmashUI.titleText(
                                AppLocalizations.of(context)!
                                    .selectedPlantNumber(plantCount),
                              )))
                        ],
                      )))
              ],
            ),
          )
        ]));
  }

  /// Build the container that holds the map and selection list
  Widget buildMapContainer(List<FieldPlant> plants) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Stack(
        children: [
          Center(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  flex: _isSelectionPanelVisible ? 1 : 2,
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: _isSelectionPanelVisible ? 5.0 : 0.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(5)),
                        border: Border.all(
                            color: FemColors.mainDecorations, width: 2),
                      ),
                      child: Column(
                        children: [
                          Expanded(child: fmap!),
                          if (_isLegendVisible &&
                              _selectedColoringCriteria != "None" &&
                              _criteriaColorMap.isNotEmpty)
                            _buildLegend(context),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_isSelectionPanelVisible) buildSelectionPanel(plants),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: 180),
      padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: FemColors.mainDecorations, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_selectedColoringCriteria} ${AppLocalizations.of(context)!.legend}:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Expanded(
            child: SingleChildScrollView(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final entries = _criteriaColorMap.entries.toList();
                  final totalItems = entries.length;
                  final itemsPerColumn = (totalItems / 2).ceil();

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: entries
                              .take(itemsPerColumn)
                              .map((entry) => _buildLegendEntry(entry))
                              .toList(),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: entries
                              .skip(itemsPerColumn)
                              .map((entry) => _buildLegendEntry(entry))
                              .toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendEntry(MapEntry<String, Color> entry) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration:
                BoxDecoration(color: entry.value, shape: BoxShape.circle),
          ),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              entry.key,
              maxLines: null,
              softWrap: true,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// Build the panel showing selected plants
  Widget buildSelectionPanel(List<FieldPlant> plants) {
    if (selectedPlants.isEmpty) {
      return Expanded(
        flex: 1,
        child: Center(
          child: SmashUI.titleText(
            AppLocalizations.of(context)!.clickOnTheLeafIconToSelectPlants,
          ),
        ),
      );
    }

    return Expanded(
      flex: 1,
      child: ListView(
          children: selectedPlants
              .asMap()
              .map((index, plantId) => MapEntry(
                    index,
                    Column(
                      children: [
                        buildSelectedPlantTile(plants, plantId),
                        if (index != selectedPlants.length - 1) const Divider(),
                      ],
                    ),
                  ))
              .values
              .toList()),
    );
  }

  /// Build a list tile for a selected plant
  Widget buildSelectedPlantTile(List<FieldPlant> plants, int plantId) {
    final plant = plants.firstWhere((p) => p.id == plantId);
    return ListTile(
      title: Text(
          "${plant.getLabel()} (${plant.id!})\n ${plant.activeMaterials!}"),
      trailing: IconButton(
        onPressed: () => removePlantFromSelection(plantId),
        icon: const Icon(Icons.close),
      ),
    );
  }

  /// Build the main body with future builders
  Widget buildBody() {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    return _isLoading
        ? Container(
            color: Colors.white,
            child: Center(
              child: SmashCircularProgress(
                label: AppLocalizations.of(context)!.loadingData,
              ),
            ),
          )
        : FutureBuilder<List>(
            future: Future.wait([fields, plants, poles]),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SmashCircularProgress(
                    label: AppLocalizations.of(context)!.loadingData);
              }
              if (snapshot.hasError) {
                return SmashUI.errorWidget(
                    "Error loading field/plant/pole data: ${snapshot.error}");
              }
              if (!snapshot.hasData || snapshot.data == null) {
                return SmashUI.errorWidget(
                    AppLocalizations.of(context)!.noDataFound);
              }

              List<Field> fieldData = snapshot.data![0] as List<Field>;
              List<FieldPlant> plantData =
                  snapshot.data![1] as List<FieldPlant>;
              List<FieldPole> poleData = snapshot.data![2] as List<FieldPole>;

              return FutureBuilder<Widget>(
                builder: (context, projectSnap) {
                  if (projectSnap.connectionState == ConnectionState.waiting) {
                    return SmashCircularProgress(
                        label: AppLocalizations.of(context)!.loadingMapData);
                  }
                  if (projectSnap.hasError) {
                    return SmashUI.errorWidget(
                        "Error building map view: ${projectSnap.error}");
                  }
                  if (!projectSnap.hasData || projectSnap.data == null) {
                    return SmashCircularProgress(
                        label: AppLocalizations.of(context)!.loadingMapData);
                  }

                  return projectSnap.data!;
                },
                future: buildFieldMap(
                  context,
                  projectState,
                  selectionState.farm,
                  selectionState.field!,
                  fieldData,
                  plantData,
                  poleData,
                ),
              );
            },
          );
  }

  /// Abstract method to build the app bar title
  Widget buildAppBarTitle();

  /// Abstract method to build app bar actions
  List<Widget> buildAppBarActions();

  /// Build the complete scaffold
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: buildAppBarTitle(),
        actions: buildAppBarActions(),
      ),
      body: buildBody(),
    );
  }
}
