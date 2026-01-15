import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/functions.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/PlantPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';

class PlantsOnMapViewer extends StatefulWidget {
  final CenterableMap fmap;
  final FemApi femApi;
  final Farm farm;
  final Field field;
  final SubField? subfield;
  final FieldRow? row;
  final bool allPlants;
  final bool showRowSelector;
  final bool? doRowMultiSelection;
  // Optional set of selected plant IDs to highlight within the map
  final Set<int>? selectedPlantIds;
  // Optional callback invoked when a plant marker is tapped; if null, defaults to opening PlantPage
  final void Function(FieldPlant plant)? onPlantTap;

  const PlantsOnMapViewer({
    Key? key,
    required this.fmap,
    required this.femApi,
    required this.farm,
    required this.field,
    this.subfield,
    this.row,
    required this.allPlants,
    this.showRowSelector = true,
    this.doRowMultiSelection = null,
    this.selectedPlantIds,
    this.onPlantTap,
  }) : super(key: key);

  @override
  _PlantsOnMapViewerState createState() => _PlantsOnMapViewerState();
}

class _PlantsOnMapViewerState extends State<PlantsOnMapViewer> {
  String _selectedColoringCriteria = "None";
  bool _isLegendVisible = false;
  final Map<String, Color> _criteriaColorMap = {};
  List<FieldPlant> _plantData = [];
  List<FieldPole> _poleData = [];
  bool _isLoading = true;
  final Map<String, List<FieldPlant>> _rows2PlantMap = {};
  List<String>? selectedRows;
  String? _rowFilter;
  bool? doRowMultiSelection;

  @override
  void initState() {
    super.initState();
    if (widget.allPlants) {
      _fetchData();
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchData() async {
    final errorMapPlants = <String, dynamic>{};
    final errorMapPoles = <String, dynamic>{};

    final plants = await widget.femApi.getPlants(
      widget.farm.id,
      widget.field.id,
      subfieldId: widget.subfield?.id,
      rowId: widget.row?.id,
      error: errorMapPlants,
    );

    if (widget.showRowSelector) {
      _rows2PlantMap.clear();
      for (FieldPlant plant in plants) {
        final rowId = plant.parentRowName;
        if (rowId != null) {
          _rows2PlantMap.putIfAbsent(rowId.toString(), () => []).add(plant);
        }
      }
      if (selectedRows == null) {
        selectedRows =
            List.from(_rows2PlantMap.keys); // Initialize with all rows selected
      }
    }

    final poles = await widget.femApi.getPoles(
      widget.farm.id,
      fieldId: widget.field.id,
      subfieldId: widget.subfield?.id,
      rowId: widget.row?.id,
      error: errorMapPoles,
    );

    GpPreferences()
        .getString(FemApi.APP_ROW_FILTER)
        .then((value) => setState(() {
              _rowFilter = value ?? "multi";
            }));

    if (mounted) {
      setState(() {
        _plantData = plants;
        _poleData = poles;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
          child: SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData));
    }

    if (!widget.allPlants) {
      return Expanded(child: widget.fmap);
    }

    if (widget.doRowMultiSelection != null) {
      doRowMultiSelection = widget.doRowMultiSelection!;
    } else if (_rowFilter == "single") {
      doRowMultiSelection = false;
    } else {
      doRowMultiSelection = true;
    }

    final selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    final List<String> _coloringOptions = [
      "None",
      "Thesis",
      "Material",
      "Observation",
      "Operation"
    ];

    var plantDataToUse = _plantData;
    if (widget.showRowSelector) {
      plantDataToUse = [];
      for (String selectedRow in selectedRows!) {
        if (_rows2PlantMap.containsKey(selectedRow)) {
          plantDataToUse.addAll(_rows2PlantMap[selectedRow]!);
        }
      }
    }

    final plantMarkers = plantDataToUse
        .map((plant) {
          final plantgeom = plant.geom;
          if (plantgeom == null) return null;

          Color backgroundColor;
          final foregroundColor = (plant.uneven_aged ?? false)
              ? FemColors.mainDanger
              : FemColors.mainDecorations;
          final bool isSelected =
              widget.selectedPlantIds?.contains(plant.id) ?? false;

          switch (_selectedColoringCriteria) {
            case "Thesis":
              final thesisName = plant.thesisName;
              backgroundColor = (thesisName == null || thesisName.isEmpty)
                  ? Colors.white
                  : getColorForCriteria(thesisName, _criteriaColorMap);
              break;
            case "Material":
              final materialName =
                  plant.activesMap["active_materials"]?.isNotEmpty ?? false
                      ? plant.activesMap["active_materials"]
                      : "Unknown Material";
              backgroundColor = (materialName == "Unknown Material")
                  ? Colors.white
                  : getColorForCriteria(materialName, _criteriaColorMap);
              break;
            case "Observation":
              final observation = plant.lastsMap["last_observation"];
              backgroundColor = (observation == null || observation.isEmpty)
                  ? Colors.white
                  : getColorForCriteria(observation, _criteriaColorMap);
              break;
            case "Operation":
              final operation = plant.lastsMap["last_operation"];
              backgroundColor = (operation == null || operation.isEmpty)
                  ? Colors.white
                  : getColorForCriteria(operation, _criteriaColorMap);
              break;
            case "None":
            default:
              backgroundColor = Colors.white;
              break;
          }
          final location =
              LatLng(plantgeom.coordinates[1], plantgeom.coordinates[0]);
          return Marker(
            width: 100.0,
            height: 40.0,
            point: location,
            child: ConstrainedBox(
              constraints: BoxConstraints.tight(const Size(1, 1)),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () async {
                    if (widget.onPlantTap != null) {
                      widget.onPlantTap!(plant);
                    } else {
                      selectionState.onPlantSelection(plant);
                      FormUrlItemsSetterHelper.setPlantSilently(
                          context, plant.id);
                      final view = await PlantPage();
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => view));
                    }
                  },
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            color:
                                isSelected ? foregroundColor : backgroundColor,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? null
                                : Border.all(color: foregroundColor, width: 1)),
                        width: 38,
                        height: 38,
                        child: plant.icon != null
                            ? SvgPicture.asset(
                                'assets/plant_icons/${plant.icon}',
                                colorFilter: ColorFilter.mode(
                                    isSelected
                                        ? FemColors.mainBackground
                                        : foregroundColor,
                                    BlendMode.srcIn),
                              )
                            : Icon(MdiIcons.leaf,
                                color: isSelected
                                    ? FemColors.mainBackground
                                    : foregroundColor),
                      ),
                      Container(width: 5),
                      Text(
                        plant.getLabel(),
                        style: TextStyle(
                            color: isSelected
                                ? FemColors.mainBackground
                                : FemColors.mainDecorations,
                            backgroundColor: isSelected
                                ? foregroundColor
                                : FemColors.mainBackground),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        })
        .whereType<Marker>()
        .toList();

    final poleMarkers = _poleData
        .map((pole) {
          final polegeom = pole.geom;
          if (polegeom == null) return null;
          final location =
              LatLng(polegeom.coordinates[1], polegeom.coordinates[0]);
          return Marker(
            width: 100.0,
            height: 40.0,
            point: location,
            child: ConstrainedBox(
              constraints: BoxConstraints.tight(const Size(1, 1)),
              child: Container(
                width: 50,
                height: 50,
                child: Icon(MdiIcons.minusThick, color: Colors.grey),
              ),
            ),
          );
        })
        .whereType<Marker>()
        .toList();

    widget.fmap.addPostLayer(
        MarkerLayer(key: ValueKey("FEM_PLANTS_LAYER"), markers: plantMarkers));
    widget.fmap.addPostLayer(
        MarkerLayer(key: ValueKey("FEM_POLES_LAYER"), markers: poleMarkers));

    widget.fmap.setExternalControls(
      coloringOptions: _coloringOptions,
      selectedColoringCriteria: _selectedColoringCriteria,
      colorByText: AppLocalizations.of(context)!.colorBy,
      clickToOpenText: AppLocalizations.of(context)!.clickOnASubfieldToOpenIt,
      onColoringCriteriaChanged: (newValue) {
        if (newValue != null) {
          setState(() {
            _selectedColoringCriteria = newValue;
            _criteriaColorMap.clear();
            _isLegendVisible = (newValue != "None");
          });
          widget.fmap.triggerRebuild(context);
        }
      },
      currentLegendVisibility: _isLegendVisible,
      onToggleLegend: () {
        setState(() {
          _isLegendVisible = !_isLegendVisible;
        });
      },
    );

    if (widget.showRowSelector && _rows2PlantMap.isNotEmpty) {
      widget.fmap.setRowSelectorData((List<String> newValue) {
        setState(() {
          selectedRows = newValue;
        });
        widget.fmap.triggerRebuild(context);
      }, _rows2PlantMap.keys.toList(), selectedRows!, doRowMultiSelection!);
    }

    return Column(
      children: [
        Expanded(child: widget.fmap),
        if (_isLegendVisible &&
            _selectedColoringCriteria != "None" &&
            _criteriaColorMap.isNotEmpty)
          _buildLegend(context),
      ],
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
}
