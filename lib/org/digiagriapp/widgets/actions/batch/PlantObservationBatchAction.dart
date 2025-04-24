import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/DataFunctions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

class PlantObservationBatchAction extends StatefulWidget {
  const PlantObservationBatchAction({Key? key}) : super(key: key);

  @override
  PlantObservationBatchActionState createState() =>
      PlantObservationBatchActionState();
}

class PlantObservationBatchActionState
    extends State<PlantObservationBatchAction> {
  List<int> selectedPlants = [];
  List<int> selectedRows = [];
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  SmashMapWidget? fmap;
  JTS.Envelope? bounds;
  var subfield;
  bool _isLoading = false;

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
                  if (selectedPlants.contains(plant.id)) {
                    selectedPlants.remove(plant.id);
                  } else {
                    selectedPlants.add(plant.id!);
                  }
                  if (plant.parentRowName != null) {
                    if (selectedRows.contains(plant.parentRowName)) {
                      selectedRows.remove(plant.parentRowName);
                    } else {
                      selectedRows.add(plant.parentRowName!);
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
                  // decoration: new BoxDecoration(
                  //   color: Colors.white,
                  //   shape: BoxShape.circle,
                  // ),
                  width: 50,
                  height: 50,
                  child: Icon(MdiIcons.minusThick, color: Colors.grey))));
    }).toList();
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    // if (fmap == null) {
    // ! TODO check the refresh engine better
    fmap = SmashMapWidget(key: UniqueKey());
    // }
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
    // }
    // fmap!.clearPostLayers();
    fmap!.addPostLayer(backgroundMap);
    fmap!.addPostLayer(GpsPositionLayer());
    fmap!.addPostLayer(MarkerLayer(key: UniqueKey(), markers: markers));
    fmap!.addPostLayer(MarkerLayer(key: UniqueKey(), markers: pole_markers));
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
              selectedPlants.isEmpty
                  ? Expanded(
                      flex: 1,
                      child: Center(
                        child: SmashUI.titleText(
                          AppLocalizations.of(context)!
                              .clickOnTheLeafIconToSelectPlants,
                        ),
                      ),
                    )
                  : Expanded(
                      flex: 1,
                      child: ListView(
                        children: selectedPlants
                            .asMap()
                            .map((index, plantId) => MapEntry(
                                  index,
                                  Column(
                                    children: [
                                      ListTile(
                                        title: Text(
                                            "${plants.firstWhere((p) => p.id == plantId).getLabel()} (${plants.firstWhere((p) => p.id == plantId).id!})\n ${plants.firstWhere((p) => p.id == plantId).activeMaterials!}"),
                                        trailing: IconButton(
                                          onPressed: () {
                                            setState(() {
                                              selectedPlants.remove(plantId);
                                            });
                                          },
                                          icon: Icon(Icons.close),
                                        ),
                                      ),
                                      if (index != selectedPlants.length - 1)
                                        Divider(),
                                    ],
                                  ),
                                ))
                            .values
                            .toList(),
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
    var formatter = DateFormat('yyyy-MM-dd HH:mm');

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    return Stack(
      children: [
        Scaffold(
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
                      child: Text(AppLocalizations.of(context)!
                          .addMultipleObservations)),
                  if (selectedPlants.isNotEmpty)
                    IconButton(
                        tooltip: AppLocalizations.of(context)!
                            .addObservationToPlants,
                        onPressed: _isLoading
                            ? null // Disable button while loading
                            : () async {
                                setState(() => _isLoading = true);
                                try {
                                  var values = await Future.wait([
                                    DataFunctions.getSubfieldsFunction(context),
                                    DataFunctions.getRowsFunction(context),
                                    DataFunctions.getPlantsFunction(context),
                                    femApi.getUsers(selectionState.farm.id),
                                    GpPreferences().getString('username'),
                                  ]);
                                  if (!mounted)
                                    return; // Check if still mounted

                                  // Ensure values are not null and cast safely
                                  List<User>? users = values[3] as List<User>?;
                                  String? username = values[4] as String?;
                                  int? observerId;
                                  if (users != null && username != null) {
                                    try {
                                      observerId = users
                                          .firstWhere((user) =>
                                              user.username == username)
                                          .id;
                                    } catch (e) {
                                      // Handle case where user is not found
                                      print(
                                          "Observer user not found: $username");
                                    }
                                  }

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => GenericFormView(
                                        "Observation",
                                        -1,
                                        canEdit: true,
                                        initialData: Map<String, dynamic>.from({
                                          "time":
                                              formatter.format(DateTime.now()),
                                          "plant": selectedPlants,
                                          "row": selectedRows,
                                          "field": [selectionState.field!.id],
                                          "subfield": [
                                            selectionState.subfield?.id
                                          ],
                                          "observer": observerId,
                                        }),
                                        excludeKeys: [
                                          "time",
                                          "plant",
                                          "row",
                                          "field",
                                          "subfield",
                                          "observer"
                                        ],
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  // Handle potential errors during async operations
                                  if (mounted) {
                                    SmashDialogs.showErrorDialog(context,
                                        "Error loading data: ${e.toString()}");
                                  }
                                } finally {
                                  // Ensure loading state is reset even if errors occur
                                  if (mounted)
                                    setState(() => _isLoading = false);
                                }
                              },
                        icon: Icon(MdiIcons.pageNext))
                ],
              ),
            ),
            body: FutureBuilder<List>(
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
                List<FieldPole> poleData = snapshot.data![2] as List<FieldPole>;

                return FutureBuilder<Widget>(
                  builder: (context, projectSnap) {
                    if (projectSnap.connectionState ==
                        ConnectionState.waiting) {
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
            )),
        if (_isLoading)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: SmashCircularProgress(
              label: AppLocalizations.of(context)!.addingObservation,
            ),
          ),
      ],
    );
  }
}
