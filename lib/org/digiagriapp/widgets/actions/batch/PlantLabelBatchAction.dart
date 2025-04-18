import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/DataFunctions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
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
import 'package:intl/intl.dart';
import 'dart:math';

class PlantLabelBatchAction extends StatefulWidget {
  const PlantLabelBatchAction({Key? key}) : super(key: key);

  @override
  PlantLabelBatchActionState createState() => PlantLabelBatchActionState();
}

class PlantLabelBatchActionState extends State<PlantLabelBatchAction> {
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  late Future<List<FieldRow>> rows;
  int? selectedPlant = null;
  SmashMapWidget? fmap;
  JTS.Envelope? bounds;
  late Future<List> futuresList;
  var subfield;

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
    rows = femApi.getRows(
      selectionState.farm.id,
      selectionState.field?.id,
      subfieldId: selectionState.subfield?.id,
    );
    futuresList = Future.wait([
      DataFunctions.getSubfieldsFunction(context),
      DataFunctions.getRowsFunction(context),
      DataFunctions.getPlantsFunction(context)
    ]);
    subfield = selectionState.subfield;
  }

  // Helper function to find which row is closest to a plant
  FieldRow? _findNearestRowToPlant(FieldPlant plant, List<FieldRow> rows) {
    if (rows.isEmpty) return null;

    // Get plant coordinates
    double plantX = plant.geom!.coordinates[0]; // longitude
    double plantY = plant.geom!.coordinates[1]; // latitude

    FieldRow? nearestRow;
    double minDistance = double.infinity;

    for (var row in rows) {
      // Extract coordinates of row polyline
      List rowCoords = row.geom!.coordinates as List;
      double rowMinDistance = double.infinity;

      // Check each segment of the row
      for (int i = 0; i < rowCoords.length - 1; i++) {
        double x1 = rowCoords[i][0]; // longitude
        double y1 = rowCoords[i][1]; // latitude
        double x2 = rowCoords[i + 1][0];
        double y2 = rowCoords[i + 1][1];

        // Calculate distance from point to line segment
        double distance =
            _distanceToLineSegment(plantX, plantY, x1, y1, x2, y2);

        if (distance < rowMinDistance) {
          rowMinDistance = distance;
        }
      }

      if (rowMinDistance < minDistance) {
        minDistance = rowMinDistance;
        nearestRow = row;
      }
    }

    return nearestRow;
  }

  // Calculate distance from point to line segment
  double _distanceToLineSegment(
      double px, double py, double x1, double y1, double x2, double y2) {
    final double A = px - x1;
    final double B = py - y1;
    final double C = x2 - x1;
    final double D = y2 - y1;

    final double dot = A * C + B * D;
    final double lenSq = C * C + D * D;
    double param = -1;

    if (lenSq != 0) {
      param = dot / lenSq;
    }

    double xx, yy;

    if (param < 0) {
      xx = x1;
      yy = y1;
    } else if (param > 1) {
      xx = x2;
      yy = y2;
    } else {
      xx = x1 + param * C;
      yy = y1 + param * D;
    }

    final double dx = px - xx;
    final double dy = py - yy;

    return sqrt(dx * dx + dy * dy);
  }

  int? _findAdjacentPlantId(int? currentPlantId, List<FieldPlant> plants,
      List<FieldRow> rows, bool findNext) {
    if (currentPlantId == null || plants.isEmpty || rows.isEmpty) {
      return null;
    }

    // Find the current plant
    FieldPlant? currentPlant;
    try {
      currentPlant = plants.firstWhere((p) => p.id == currentPlantId);
    } catch (e) {
      return null; // Plant not found
    }

    // Find the row that contains the current plant
    FieldRow? plantRow = _findNearestRowToPlant(currentPlant, rows);
    if (plantRow == null) {
      return null; // No row found
    }

    // Get all plants that are closest to this row
    List<FieldPlant> plantsInRow = [];
    for (var plant in plants) {
      FieldRow? nearestRow = _findNearestRowToPlant(plant, rows);
      if (nearestRow != null && nearestRow.id == plantRow.id) {
        plantsInRow.add(plant);
      }
    }

    if (plantsInRow.length <= 1) {
      return null; // No other plants in this row
    }

    // Calculate position along the row for each plant
    final rowCoords = plantRow.geom!.coordinates as List;
    plantsInRow.sort((a, b) {
      // Simple sorting by longitude if the row is mostly east-west oriented
      // For more complex row shapes, we could use projection onto the row polyline
      return a.geom!.coordinates[0].compareTo(b.geom!.coordinates[0]);
    });

    // Find index of current plant in sorted list
    int currentIndex = plantsInRow.indexWhere((p) => p.id == currentPlantId);
    if (currentIndex == -1) return null;

    // Return previous or next plant ID
    if (findNext) {
      if (currentIndex < plantsInRow.length - 1) {
        return plantsInRow[currentIndex + 1].id;
      }
    } else {
      if (currentIndex > 0) {
        return plantsInRow[currentIndex - 1].id;
      }
    }

    return null; // No previous/next plant found
  }

  Future<Widget> _getFieldData(
      BuildContext context,
      FemProjectState projectState,
      Farm farm,
      Field infield,
      List<Field> fields,
      List<FieldPlant> plants,
      List<FieldPole> poles,
      List<FieldRow> rows) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    var formatter = DateFormat('yyyy-MM-dd');
    Field field = fields.firstWhere((f) => f.id == infield.id);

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
                onTap: () {
                  if (fmap != null) {
                    bounds = fmap!.getBounds();
                  }
                  setState(() {
                    if (selectedPlant == plant.id) {
                      selectedPlant = null;
                    } else {
                      selectedPlant = plant.id;
                    }
                  });
                },
                child: Row(
                  children: [
                    Container(
                      decoration: new BoxDecoration(
                        color: selectedPlant == plant.id ? color : Colors.white,
                        shape: BoxShape.circle,
                      ),
                      width: 38,
                      height: 38,
                      child: plant.icon != null
                          ? SvgPicture.asset(
                              'assets/plant_icons/${plant.icon}',
                              colorFilter: ColorFilter.mode(
                                  selectedPlant == plant.id
                                      ? FemColors.mainBackground
                                      : color,
                                  BlendMode.srcIn),
                            )
                          : Icon(
                              MdiIcons.leaf,
                              color: selectedPlant == plant.id
                                  ? FemColors.mainBackground
                                  : color,
                            ),
                    ),
                    Container(
                      height: 5,
                    ),
                    Text(
                      plant.getLabel(),
                      style: TextStyle(
                        color: selectedPlant == plant.id
                            ? FemColors.mainBackground
                            : color,
                        backgroundColor:
                            selectedPlant == plant.id ? color : Colors.white,
                      ),
                    )
                  ],
                ),
              )));
    }).toList();

    final pole_markers = poles.map((pole) {
      return Marker(
        key: ValueKey(pole.id),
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

    final rowPolylines = rows.map((r) {
      final pts = (r.geom!.coordinates as List)
          .map<LatLng>((c) => LatLng(c[1], c[0]))
          .toList();
      return Polyline(
        points: pts,
        color: FemColors.mainDecorations,
        strokeWidth: 2.0,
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
    fmap!.addPostLayer(PolylineLayer(
      key: ValueKey("FEM_ROW_LAYER"),
      polylines: rowPolylines,
    ));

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
                child: selectedPlant != null
                    ? FutureBuilder(
                        future: futuresList,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return SmashUI.errorWidget(
                                snapshot.error.toString());
                          } else if (snapshot.connectionState ==
                                  ConnectionState.none ||
                              snapshot.data == null) {
                            return SmashCircularProgress(
                                label:
                                    AppLocalizations.of(context)!.loadingData);
                          }
                          var title = Text(
                            "Create new thesis label\nfor plant id: $selectedPlant",
                            softWrap: true,
                          );
                          final prevId = _findAdjacentPlantId(
                              selectedPlant!, plants, rows, false);
                          final nextId = _findAdjacentPlantId(
                              selectedPlant!, plants, rows, true);
                          return Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.arrow_back),
                                onPressed: prevId != null
                                    ? () =>
                                        setState(() => selectedPlant = prevId)
                                    : null,
                              ),
                              Expanded(
                                child: GenericFormView(
                                  key: Key(selectedPlant.toString()),
                                  FemFormNames.THESISPLANT,
                                  -1,
                                  title: title.data!,
                                  canEdit: true,
                                  hideBackButton: true,
                                  initialData: {
                                    "start_date":
                                        formatter.format(DateTime.now()),
                                    "plant": selectedPlant,
                                  },
                                  excludeKeys: ["plant"],
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.arrow_forward),
                                onPressed: nextId != null
                                    ? () =>
                                        setState(() => selectedPlant = nextId)
                                    : null,
                              ),
                            ],
                          );
                        })
                    : Center(
                        child: SmashUI.titleText(
                          AppLocalizations.of(context)!
                              .clickOnTheLeafIconToSelectPlants,
                        ),
                      ),
              ),
            ]))
      ]),
    );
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
                  MdiIcons.playlistRemove,
                  color: FemColors.mainBackground,
                ),
              ),
              Expanded(
                  child: Text(AppLocalizations.of(context)!.addMultipleLabels)),
            ],
          ),
        ),
        body: FutureBuilder<List>(
          future: Future.wait([fields, plants, poles, rows]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return SmashCircularProgress(
                  label: AppLocalizations.of(context)!.loadingData);
            }

            return FutureBuilder(
              builder: (context, projectSnap) {
                if (projectSnap.hasError) {
                  return SmashUI.errorWidget(projectSnap.error.toString());
                } else if (projectSnap.connectionState ==
                        ConnectionState.none ||
                    projectSnap.data == null) {
                  return SmashCircularProgress(
                      label: AppLocalizations.of(context)!.loadingData);
                }

                Widget widget = projectSnap.data! as Widget;

                return widget;
              },
              future: _getFieldData(
                  context,
                  projectState,
                  selectionState.farm,
                  selectionState.field!,
                  snapshot.data![0],
                  snapshot.data![1],
                  snapshot.data![2],
                  snapshot.data![3]),
            );
          },
        ));
  }
}
