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
        sourcePlant.getLabel(),
        sourcePlant.id.toString(),
        targetPlant.id.toString(),
        sourcePlant.getLabel(),
        targetPlant.getLabel(),
      ),
    );

    if (doMove == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        // First, update the end date of the source plant to today
        await _updatePlantEndDate(sourcePlant);

        // Add a small delay to ensure the backend processes the update
        await Future.delayed(Duration(milliseconds: 500));

        // Then create a new label on the target plant with the same information
        await _createNewLabelOnPlant(sourcePlant, targetPlant);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.labelMoveConfirmed(
                  sourcePlant.getLabel(), targetPlant.getLabel()),
            ),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error moving label: $e"),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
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
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      throw Exception("Unable to connect to the server");
    }

    List<ThesisPlant> thesisPlants = [];

    // Get the ThesisPlant for the source plant
    thesisPlants = await femApi.getThesisPlants(
      selectionState.farm.id,
      fieldId: selectionState.field?.id,
      plantId: plant.id,
      subfieldId: selectionState.subfield?.id,
      rowId: plant.parentRowName,
    );

    if (thesisPlants.isEmpty) {
      throw Exception("No active thesis found on source plant");
    }

    ThesisPlant thesisPlant = thesisPlants.first;

    // Check if the thesis is already ended
    if (thesisPlant.end_date != null && thesisPlant.end_date!.isNotEmpty) {
      throw Exception("Source plant thesis is already ended");
    }

    // Set the end date to today (ISO format, date only)
    thesisPlant.end_date = DateTime.now().toIso8601String().split('T')[0];

    // Prepare error map for API call
    Map<String, dynamic> error = {};
    // await femApi.putThesisPlant(
    //   selectionState.farm.id,
    //   thesisPlant.id,
    //   thesisPlant.toMap(),
    //   error: error,
    // );

    if (error.isNotEmpty) {
      throw Exception(
          "Failed to update thesis plant: ${error['error'] ?? error.toString()}");
    }
  }

  Future<void> _createNewLabelOnPlant(
      FieldPlant sourcePlant, FieldPlant targetPlant) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      throw Exception("Unable to connect to the server");
    }

    // Get the ThesisPlant for the source plant
    List<ThesisPlant> thesisPlants = await femApi.getThesisPlants(
      selectionState.farm.id,
      fieldId: selectionState.field?.id,
      plantId: sourcePlant.id,
      subfieldId: selectionState.subfield?.id,
      rowId: sourcePlant.parentRowName,
    );

    if (thesisPlants.isEmpty) {
      throw Exception("No thesis found on source plant");
    }

    // Check if target plant already has an active thesis
    List<ThesisPlant> targetThesisPlants = await femApi.getThesisPlants(
      selectionState.farm.id,
      fieldId: selectionState.field?.id,
      plantId: targetPlant.id,
      subfieldId: selectionState.subfield?.id,
      rowId: targetPlant.parentRowName,
    );

    // Check for active thesis on target plant
    bool hasActiveThesis = targetThesisPlants
        .any((thesis) => thesis.end_date == null || thesis.end_date!.isEmpty);

    if (hasActiveThesis) {
      throw Exception("Target plant already has an active thesis");
    }

    ThesisPlant sourceThesis = thesisPlants.first;

    // Create a new ThesisPlant for the target plant, copying all fields except id and plant_id
    ThesisPlant newThesis = ThesisPlant();
    newThesis.populateFromMap(sourceThesis.toMap());
    newThesis.id = null; // Let backend assign new id
    newThesis.plant = targetPlant.id;
    newThesis.start_date = DateTime.now().toIso8601String().split('T')[0];
    newThesis.end_date = null;

    // Prepare error map for API call
    Map<String, dynamic> error = {};
    await femApi.postThesisPlant(
      selectionState.farm.id,
      newThesis.toMap(),
      error: error,
    );

    if (error.isNotEmpty) {
      String errorMessage = "Failed to create new thesis plant";
      if (error['__all__'] != null) {
        errorMessage += ": ${error['__all__'][0]}";
      } else if (error['error'] != null) {
        errorMessage += ": ${error['error']}";
      } else {
        errorMessage += ": ${error.toString()}";
      }
      throw Exception(errorMessage);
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
