import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/functions.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/PlantsOnMapViewer.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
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
  CenterableMap? fmap;
  JTS.Envelope? bounds;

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
                // Setup CenterableMap and initial view
                var geom =
                    selectionState.subfield?.geom ?? selectionState.field!.geom;
                if (geom == null) {
                  return SmashUI.errorWidget(AppLocalizations.of(context)!
                      .couldNotLoadSubfieldGeometry);
                }
                List<double> wsen = geom.bbox!;

                // Use default map rotation setting to avoid async calls in build
                bool mapRotation = FemDefaultConfig.mapRotation;

                fmap = CenterableMap(key: UniqueKey());
                if (bounds != null) {
                  fmap!.setInitParameters(
                    maxZoom: 25,
                    initBounds: bounds,
                    canRotate: mapRotation,
                  );
                } else {
                  fmap!.setInitParameters(
                    maxZoom: 25,
                    initBounds: JTS.Envelope.fromCoordinates(
                      JTS.Coordinate(wsen[0], wsen[1]),
                      JTS.Coordinate(wsen[2], wsen[3]),
                    ),
                    canRotate: mapRotation,
                  );
                }

                final projectState =
                    Provider.of<FemProjectState>(context, listen: false);
                final femApi = projectState.getFemApi();
                if (femApi == null) {
                  return SmashUI.errorWidget(
                      AppLocalizations.of(context)!.unableToConnectToTheServer);
                }

                final selectedIds = <int>{
                  if (fromPlant?.id != null) fromPlant!.id!,
                  if (toPlant?.id != null) toPlant!.id!,
                };

                return Container(
                  decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(5)),
                      border: Border.all(
                          color: FemColors.mainDecorations, width: 2)),
                  child: Column(
                    children: [
                      Expanded(
                        child: PlantsOnMapViewer(
                          fmap: fmap!,
                          femApi: femApi,
                          farm: selectionState.farm,
                          field: selectionState.field!,
                          subfield: selectionState.subfield,
                          allPlants: true,
                          showRowSelector: false,
                          selectedPlantIds: selectedIds,
                          onPlantTap: (p) {
                            if (fmap != null) {
                              bounds = fmap!.getBounds();
                            }
                            _onPlantSelected(p);
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          AppLocalizations.of(context)!
                              .clickOnTheLeafIconToSelectPlants,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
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
        if (materials.isEmpty) {
          SmashDialogs.showErrorDialog(
              context,
              AppLocalizations.of(context)!
                  .materialNotFound(materialId.toString()));
          return;
        }
        MaterialData materialToCopy = materials.first;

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
