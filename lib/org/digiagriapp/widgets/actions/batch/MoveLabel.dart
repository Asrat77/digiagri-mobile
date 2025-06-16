import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class MoveLabel extends StatefulWidget {
  const MoveLabel({Key? key}) : super(key: key);

  @override
  MoveLabelState createState() => MoveLabelState();
}

class MoveLabelState extends State<MoveLabel> {
  List<int> selectedPlants = [];
  List<int> selectedRows = [];
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  CenterableMap? fmap;
  JTS.Envelope? bounds;
  var subfield;
  bool _isLoading = false;
  List<FieldPlant> allPlants = [];

  @override
  void initState() {
    super.initState();
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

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
    subfield = selectionState.subfield;
  }

  Future<void> _showMoveLabelConfirmationDialog(
      FieldPlant sourcePlant, FieldPlant targetPlant) async {
    bool? doMove = await SmashDialogs.showConfirmDialog(
      context,
      AppLocalizations.of(context)!.moveLabelDialogTitle,
      AppLocalizations.of(context)!.moveLabelConfirmationMessage(
          sourcePlant.getLabel(), targetPlant.getLabel()),
    );

    if (doMove == true) {
      // Update the end date of the source plant to today
      await _updatePlantEndDate(sourcePlant);

      // Create a new label on the target plant with the same information
      await _createNewLabelOnPlant(sourcePlant, targetPlant);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.labelMoveConfirmed(
                sourcePlant.getLabel(), targetPlant.getLabel()),
          ),
        ),
      );
    }

    // Clear selection after dialog
    setState(() {
      selectedPlants.clear();
      selectedRows.clear();
    });
  }

  Future<Widget> _getFieldData(
      BuildContext context,
      FemProjectState projectState,
      Farm farm,
      Field infield,
      List<Field> fields,
      List<FieldPlant> plants,
      List<FieldPole> poles) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }
    Field field = fields.firstWhere((f) => f.id == infield.id);

    // Store all plants for easy access
    allPlants = plants;

    var geom;
    if (subfield != null) {
      geom = subfield.geom!;
    } else {
      geom = field.geom!;
    }
    List<double> wsen = geom.bbox;
    var backgroundMap = await FemMaps.getMapFromPreferences();

    final markers = plants.map((plant) {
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
              onTap: () async {
                if (fmap != null) {
                  bounds = fmap!.getBounds();
                }
                setState(() {
                  // Handle plant selection logic for move label
                  if (selectedPlants.contains(plant.id)) {
                    // Deselect if already selected
                    selectedPlants.remove(plant.id);
                    if (plant.parentRowName != null &&
                        selectedRows.contains(plant.parentRowName)) {
                      selectedRows.remove(plant.parentRowName);
                    }
                  } else {
                    // Check if we're adding the second plant
                    if (selectedPlants.length == 1) {
                      // Second plant selected - show confirmation dialog
                      selectedPlants.add(plant.id!);

                      // Find the source and target plants
                      FieldPlant sourcePlant = allPlants
                          .firstWhere((p) => p.id == selectedPlants[0]);
                      FieldPlant targetPlant = allPlants
                          .firstWhere((p) => p.id == selectedPlants[1]);

                      // Show confirmation dialog
                      _showMoveLabelConfirmationDialog(
                          sourcePlant, targetPlant);
                    } else if (selectedPlants.isEmpty) {
                      // First plant selected
                      selectedPlants.add(plant.id!);
                      if (plant.parentRowName != null) {
                        selectedRows.add(plant.parentRowName!);
                      }
                    } else {
                      // More than 2 plants - reset selection and start fresh
                      selectedPlants.clear();
                      selectedRows.clear();
                      selectedPlants.add(plant.id!);
                      if (plant.parentRowName != null) {
                        selectedRows.add(plant.parentRowName!);
                      }
                    }
                  }
                });
              },
              child: Row(
                children: [
                  Container(
                    decoration: new BoxDecoration(
                      color: selectedPlants.contains(plant.id)
                          ? color
                          : Colors.white,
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
                                    : color,
                                BlendMode.srcIn),
                          )
                        : Icon(
                            MdiIcons.leaf,
                            color: selectedPlants.contains(plant.id)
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
                      color: selectedPlants.contains(plant.id)
                          ? FemColors.mainBackground
                          : color,
                      backgroundColor: selectedPlants.contains(plant.id)
                          ? color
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
                  child: Icon(MdiIcons.minusThick, color: Colors.grey))));
    }).toList();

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
    fmap!.addPostLayer(MarkerLayer(key: UniqueKey(), markers: markers));
    fmap!.addPostLayer(MarkerLayer(key: UniqueKey(), markers: pole_markers));

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(5)),
            border: Border.all(color: FemColors.mainDecorations, width: 2)),
        child: fmap,
      ),
    );
  }

  Future<void> _updatePlantEndDate(FieldPlant plant) async {
    try {
      FemProjectState projectState =
          Provider.of<FemProjectState>(context, listen: false);
      FemSelectionState selectionState =
          Provider.of<FemSelectionState>(context, listen: false);

      var femApi = projectState.getFemApi();
      if (femApi == null) {
        throw Exception("Unable to connect to the server");
      }

      // Get materials for the plant
      List<MaterialData> materials = await femApi.getMaterials(
        selectionState.farm.id,
        selectionState.field?.id,
        plantId: plant.id,
        subfieldId: selectionState.subfield?.id,
        rowId: plant.parentRowName,
      );

      // Find the active material (material without end_date or with future end_date)
      MaterialData? activeMaterial;
      for (var material in materials) {
        if (material.active == true ||
            (material.end_date == null || material.end_date!.isEmpty)) {
          activeMaterial = material;
          break;
        }
      }

      if (activeMaterial != null) {
        // Format today's date in the expected format (YYYY-MM-DD)
        String todayDate = DateTime.now().toIso8601String().split('T')[0];

        // Update the material's end date
        activeMaterial.end_date = todayDate;

        // Send the update to the API
        Map<String, dynamic> error = {};
        await femApi.putMaterial(
          selectionState.farm.id,
          selectionState.field?.id,
          activeMaterial.id,
          activeMaterial.toMap(),
          error: error,
        );

        if (error.isNotEmpty) {
          throw Exception("Failed to update plant end date: ${error['error']}");
        }
      }
    } catch (e) {
      // Show error message to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error updating plant end date: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _createNewLabelOnPlant(
      FieldPlant sourcePlant, FieldPlant targetPlant) async {
    try {
      FemProjectState projectState =
          Provider.of<FemProjectState>(context, listen: false);
      FemSelectionState selectionState =
          Provider.of<FemSelectionState>(context, listen: false);

      var femApi = projectState.getFemApi();
      if (femApi == null) {
        throw Exception("Unable to connect to the server");
      }

      // Get the active material from the source plant
      List<MaterialData> sourceMaterials = await femApi.getMaterials(
        selectionState.farm.id,
        selectionState.field?.id,
        plantId: sourcePlant.id,
        subfieldId: selectionState.subfield?.id,
        rowId: sourcePlant.parentRowName,
      );

      // Find the active material from source plant
      MaterialData? sourceMaterial;
      for (var material in sourceMaterials) {
        if (material.active == true ||
            (material.end_date == null || material.end_date!.isEmpty)) {
          sourceMaterial = material;
          break;
        }
      }

      if (sourceMaterial != null) {
        // First, check if the target plant already has materials
        List<MaterialData> targetMaterials = await femApi.getMaterials(
          selectionState.farm.id,
          selectionState.field?.id,
          plantId: targetPlant.id,
          subfieldId: selectionState.subfield?.id,
          rowId: targetPlant.parentRowName,
        );

        // Check if target plant already has a similar active material
        bool hasCompatibleMaterial = false;
        MaterialData? existingMaterial;

        for (var material in targetMaterials) {
          if ((material.active == true ||
                  (material.end_date == null || material.end_date!.isEmpty)) &&
              material.variety == sourceMaterial.variety &&
              material.spacing == sourceMaterial.spacing &&
              material.form == sourceMaterial.form &&
              material.status == sourceMaterial.status &&
              material.clone == sourceMaterial.clone &&
              material.rootstock == sourceMaterial.rootstock &&
              material.rootstock_clone == sourceMaterial.rootstock_clone &&
              material.creation_type == sourceMaterial.creation_type &&
              material.nursery == sourceMaterial.nursery) {
            hasCompatibleMaterial = true;
            existingMaterial = material;
            break;
          }
        }

        if (hasCompatibleMaterial && existingMaterial != null) {
          // Target plant already has compatible material, just update its start date if needed
          if (existingMaterial.start_date.isEmpty ||
              DateTime.parse(existingMaterial.start_date)
                  .isAfter(DateTime.now())) {
            existingMaterial.start_date =
                DateTime.now().toIso8601String().split('T')[0];

            Map<String, dynamic> error = {};
            await femApi.putMaterial(
              selectionState.farm.id,
              selectionState.field?.id,
              existingMaterial.id,
              existingMaterial.toMap(),
              error: error,
            );

            if (error.isNotEmpty) {
              throw Exception(
                  "Failed to update existing material: ${error['error']}");
            }
          }
          // If material is already active and has correct start date, no action needed
        } else {
          // Create a new material for the target plant
          MaterialData newMaterial = MaterialData();

          // Copy all the information from source material except id and plant assignment
          newMaterial.start_date =
              DateTime.now().toIso8601String().split('T')[0]; // Today's date
          newMaterial.end_date = null; // New material is active, no end date
          newMaterial.variety = sourceMaterial.variety;
          newMaterial.variety_name = sourceMaterial.variety_name;
          newMaterial.specie = sourceMaterial.specie;
          newMaterial.genus = sourceMaterial.genus;
          newMaterial.family = sourceMaterial.family;
          newMaterial.active = true;
          newMaterial.spacing = sourceMaterial.spacing;
          newMaterial.system = sourceMaterial.system;
          newMaterial.form = sourceMaterial.form;
          newMaterial.status = sourceMaterial.status;
          newMaterial.clone = sourceMaterial.clone;
          newMaterial.rootstock = sourceMaterial.rootstock;
          newMaterial.rootstock_clone = sourceMaterial.rootstock_clone;
          newMaterial.creation_type = sourceMaterial.creation_type;
          newMaterial.nursery = sourceMaterial.nursery;
          newMaterial.supplier = sourceMaterial.supplier;
          newMaterial.full_name = sourceMaterial.full_name;

          // Assign to the target plant
          newMaterial.field = [selectionState.field?.id];
          if (selectionState.subfield != null) {
            newMaterial.subfield = [selectionState.subfield!.id];
          }
          if (targetPlant.parentRowName != null) {
            newMaterial.row = [targetPlant.parentRowName];
          }
          newMaterial.plant = [targetPlant.id];

          // Send the new material to the API
          Map<String, dynamic> error = {};
          await femApi.postMaterial(
            selectionState.farm.id,
            selectionState.field?.id,
            newMaterial.toMap(),
            error: error,
          );

          if (error.isNotEmpty) {
            throw Exception("Failed to create new label: ${error['error']}");
          }
        }
      } else {
        throw Exception("No active material found on source plant");
      }
    } catch (e) {
      // Show error message to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error creating new label: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    return Scaffold(
        appBar: AppBar(
          title: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Icon(
                  MdiIcons.fileDocumentOutline,
                  color: FemColors.mainBackground,
                ),
              ),
              Expanded(child: Text(AppLocalizations.of(context)!.moveLabels)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: AppLocalizations.of(context)!.processLabels,
              onPressed: selectedPlants.isNotEmpty
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(AppLocalizations.of(context)!
                              .processingLabelsForPlants(
                                  selectedPlants.length)),
                        ),
                      );
                    }
                  : null,
              icon: Icon(MdiIcons.checkAll),
            ),
          ],
        ),
        body: _isLoading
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

                  // Safely access data after checks
                  List<Field> fieldData = snapshot.data![0] as List<Field>;
                  List<FieldPlant> plantData =
                      snapshot.data![1] as List<FieldPlant>;
                  List<FieldPole> poleData =
                      snapshot.data![2] as List<FieldPole>;

                  return FutureBuilder<Widget>(
                    builder: (context, projectSnap) {
                      if (projectSnap.connectionState ==
                          ConnectionState.waiting) {
                        return SmashCircularProgress(
                            label:
                                AppLocalizations.of(context)!.loadingMapData);
                      }
                      if (projectSnap.hasError) {
                        return SmashUI.errorWidget(
                            "Error building map view: ${projectSnap.error}");
                      }
                      if (!projectSnap.hasData || projectSnap.data == null) {
                        return SmashCircularProgress(
                            label:
                                AppLocalizations.of(context)!.loadingMapData);
                      }

                      Widget widget = projectSnap.data!;
                      return widget;
                    },
                    future: _getFieldData(
                        context,
                        projectState,
                        selectionState.farm,
                        selectionState.field!,
                        fieldData,
                        plantData,
                        poleData),
                  );
                },
              ));
  }
}
