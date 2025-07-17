import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/functions.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class CopyMaterialWidget extends StatefulWidget {
  const CopyMaterialWidget({super.key});

  @override
  State<CopyMaterialWidget> createState() => _CopyMaterialWidgetState();
}

class _CopyMaterialWidgetState extends State<CopyMaterialWidget> {
  FieldPlant? fromPlant;
  FieldPlant? toPlant;
  late Future<List<FieldPlant>> plants;
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    plants = _loadPlants();
  }

  Future<List<FieldPlant>> _loadPlants() async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    if (selectionState.field != null) {
      var allPlants = await projectState.getFemApi()?.getPlants(
          selectionState.farm.id!, selectionState.field!.id!,
          subfieldId: selectionState.subfield?.id, error: {});
      if (allPlants != null) {
        return allPlants;
      }
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.copyMaterial,
        ),
      ),
      body: selectionState.field != null
          ? FutureBuilder<List<FieldPlant>>(
              future: plants,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return SmashCircularProgress(
                      label: AppLocalizations.of(context)!.loadingData);
                }
                if (snapshot.hasError) {
                  return SmashUI.errorWidget(snapshot.error.toString());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                      child: Text(AppLocalizations.of(context)!.noPlantsFound));
                }
                final plantMarkers = snapshot.data!.map((p) {
                  var color;
                  if (p.uneven_aged != null && p.uneven_aged!) {
                    color = FemColors.mainDanger;
                  } else {
                    color = FemColors.mainDecorations;
                  }
                  bool isSelected =
                      fromPlant?.id == p.id || toPlant?.id == p.id;

                  return Marker(
                      width: 100.0,
                      height: 40.0,
                      point: LatLng(
                          p.geom!.coordinates[1], p.geom!.coordinates[0]),
                      child: GestureDetector(
                        onTap: () {
                          _onPlantSelected(p);
                        },
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Row(
                            children: [
                              Container(
                                decoration: new BoxDecoration(
                                  color: isSelected ? color : Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                width: 38,
                                height: 38,
                                child: p.icon != null
                                    ? SvgPicture.asset(
                                        'assets/plant_icons/${p.icon}',
                                        colorFilter: ColorFilter.mode(
                                            isSelected
                                                ? FemColors.mainBackground
                                                : color,
                                            BlendMode.srcIn),
                                      )
                                    : Icon(
                                        MdiIcons.leaf,
                                        color: isSelected
                                            ? FemColors.mainBackground
                                            : color,
                                      ),
                              ),
                              Container(
                                height: 5,
                              ),
                              Text(
                                p.getLabel(),
                                style: TextStyle(
                                  color: isSelected
                                      ? FemColors.mainBackground
                                      : color,
                                  backgroundColor:
                                      isSelected ? color : Colors.white,
                                ),
                              )
                            ],
                          ),
                        ),
                      ));
                }).toList();

                // Determine the center point - use subfield centroid if available, otherwise field centroid
                var geom =
                    selectionState.subfield!.geom ?? selectionState.field!.geom;
                if (geom == null) {
                  return SmashUI.errorWidget(AppLocalizations.of(context)!
                      .couldNotLoadSubfieldGeometry);
                }
                List<double> wsen = geom.bbox!;

                return FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCameraFit: CameraFit.bounds(
                        bounds: LatLngBounds.fromPoints([
                      LatLng(wsen[1], wsen[0]),
                      LatLng(wsen[3], wsen[2]),
                    ])),
                  ),
                  children: [
                    FutureBuilder<TileLayer>(
                      future: FemMaps.getMapFromPreferences(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return snapshot.data!;
                        } else {
                          return Container();
                        }
                      },
                    ),
                    MarkerLayer(
                      markers: plantMarkers,
                    ),
                  ],
                );
              },
            )
          : Center(
              child:
                  Text(AppLocalizations.of(context)!.pleaseSelectAFieldFirst),
            ),
    );
  }

  void _onPlantSelected(FieldPlant plant) {
    setState(() {
      if (fromPlant?.id == plant.id) {
        // If the same plant is clicked again, deselect it
        fromPlant = null;
      } else if (toPlant?.id == plant.id) {
        // If the same plant is clicked again, deselect it
        toPlant = null;
      } else if (fromPlant == null) {
        fromPlant = plant;
      } else if (toPlant == null) {
        toPlant = plant;
        _showConfirmationDialog();
      }
    });
  }

  void _showConfirmationDialog() {
    if (fromPlant == null || toPlant == null) {
      return;
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.confirmCopy),
          content: Text(AppLocalizations.of(context)!.confirmCopyMaterialById(
              fromPlant!.id!.toString(), toPlant!.id!.toString())),
          actions: <Widget>[
            TextButton(
              child: Text(AppLocalizations.of(context)!.cancel),
              onPressed: () {
                setState(() {
                  fromPlant = null;
                  toPlant = null;
                });
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(AppLocalizations.of(context)!.confirm),
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog first
                await _copyMaterial();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _copyMaterial() async {
    if (fromPlant == null || toPlant == null) {
      return;
    }
    if (fromPlant!.activeMaterialsId == null ||
        fromPlant!.activeMaterialsId!.isEmpty) {
      SmashDialogs.showErrorDialog(
          context, AppLocalizations.of(context)!.noActiveMaterialsToCopy);
      return;
    }

    try {
      FemProjectState projectState =
          Provider.of<FemProjectState>(context, listen: false);
      var femApi = projectState.getFemApi();
      if (femApi != null) {
        Map<String, dynamic> error = {};
        // Get the material name from the first active material
        var materialId = fromPlant!.activeMaterialsId!.first;

        FemSelectionState selectionState =
            Provider.of<FemSelectionState>(context, listen: false);

        // Get all materials to find the ID of the material with the matching name
        List<MaterialData> materials = await femApi.getMaterials(
            selectionState.farm.id!, selectionState.field!.id!,
            error: error, materialId: materialId);

        if (error.isNotEmpty) {
          SmashDialogs.showErrorDialog(
              context,
              AppLocalizations.of(context)!
                  .errorRetrievingMaterials(error['error']));
          return;
        }
        MaterialData? materialToCopy = materials.first;

        if (materialToCopy == null) {
          SmashDialogs.showErrorDialog(
              context,
              AppLocalizations.of(context)!
                  .materialNotFound(materials.first.toString()));
          return;
        }

        if (materialToCopy.plant != null) {
          materialToCopy.plant?.add(toPlant!.id!);
        } else {
          materialToCopy.plant = [toPlant!.id!];
        } // Ensure plant is initialize
        convertMaterial(materialToCopy.toMap());

        // Use putMaterial with the material ID and plant data
        await femApi.putMaterial(
            selectionState.farm.id!,
            selectionState.field!.id!,
            materialToCopy.id!,
            materialToCopy.toMap(),
            error: error);

        if (error.isNotEmpty) {
          SmashDialogs.showErrorDialog(
              context,
              AppLocalizations.of(context)!
                  .errorCopyingMaterial(error['error']));
        } else {
          SmashDialogs.showToast(context,
              AppLocalizations.of(context)!.materialCopiedSuccessfully);
          // Refresh the plants list to show the updated state
          setState(() {
            plants = _loadPlants();
          });
        }
      } else {
        SmashDialogs.showErrorDialog(
            context, AppLocalizations.of(context)!.unableToConnectToTheServer);
      }
    } catch (e) {
      SmashDialogs.showErrorDialog(context,
          AppLocalizations.of(context)!.errorCopyingMaterial(e.toString()));
    }

    setState(() {
      fromPlant = null;
      toPlant = null;
    });
  }
}
