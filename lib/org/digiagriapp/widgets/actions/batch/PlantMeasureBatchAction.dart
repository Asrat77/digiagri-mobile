import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/DataFunctions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/form_consts.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/PlantNavigationUtils.dart';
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
import 'package:intl/intl.dart';
import 'PlantNavigationControls.dart'; // Import the new widget

class PlantMeasureBatchAction extends StatefulWidget {
  MeasureType measureType;
  PlantMeasureBatchAction(this.measureType, {Key? key}) : super(key: key);

  @override
  PlantMeasureBatchActionState createState() => PlantMeasureBatchActionState();
}

class PlantMeasureBatchActionState extends State<PlantMeasureBatchAction> {
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  CenterableMap? fmap;
  JTS.Envelope? bounds;
  int? selectedPlant = null;
  int? selectedRow = null;
  late Future<List> futuresList;
  late Future<List<FieldRow>> rows;
  var subfield;

  // State for navigation mode
  String _navigationMode = 'all'; // Default mode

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
      DataFunctions.getPlantsFunction(context),
      femApi.getUsers(selectionState.farm.id),
      GpPreferences().getString('username'),
      rows, // Ensure rows future is included
      plants // Ensure plants future is included for the navigation widget
    ]);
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

    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    var formatter = DateFormat('yyyy-MM-dd HH:mm');
    Field field = fields.firstWhere((f) => f.id == infield.id);
    var subfield = selectionState.subfield;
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
                      selectedRow = null;
                    } else {
                      selectedPlant = plant.id;
                      selectedRow = plant.parentRowName;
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
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    // if (fmap == null) {
    // ! TODO check the refresh engine better
    fmap = CenterableMap(key: UniqueKey());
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
              Expanded(
                flex: 1,
                child: selectedPlant != null
                    ? FutureBuilder<List>(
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

                          if (!snapshot.hasData) {
                            return SmashCircularProgress(
                                label:
                                    AppLocalizations.of(context)!.loadingData);
                          }
                          var title = Text(
                            "Create new measure\nfor plant id: $selectedPlant",
                            softWrap: true,
                          );

                          List<FormItemTypeConverter> converters =
                              getFormItemTypeConverters();

                          final List<FieldRow> rowsList = snapshot.data![5];
                          final List<FieldPlant> plantsList = snapshot.data![6];

                          return Column(
                            // Changed from Row to Column
                            children: [
                              Expanded(
                                child: GenericFormView(
                                  key: Key(selectedPlant.toString()),
                                  FemFormNames.MEASURE,
                                  -1,
                                  title: title.data!,
                                  canEdit: true,
                                  hideBackButton: true,
                                  returnPop: false,
                                  initialData: Map<String, dynamic>.from({
                                    "time": formatter.format(DateTime.now()),
                                    "plant": [selectedPlant],
                                    "row": [selectedRow],
                                    "field": [selectionState.field!.id],
                                    "subfield": selectionState.subfield != null
                                        ? [selectionState.subfield!.id]
                                        : null,
                                    "integrity": true,
                                    "observer": snapshot.data![4] != null
                                        ? snapshot.data![3]
                                            .firstWhere((user) =>
                                                user.username ==
                                                snapshot.data![4])
                                            .id
                                        : null,
                                    "valuetype": widget.measureType.id,
                                  }),
                                  excludeKeys: [
                                    "time",
                                    "plant",
                                    "row",
                                    "field",
                                    "subfield",
                                    "integrity",
                                    "observer"
                                  ],
                                  formItemTypeConverters: converters,
                                ),
                              ),
                              // Use the new PlantNavigationControls widget
                              PlantNavigationControls(
                                selectedPlantId: selectedPlant!,
                                plants: plantsList,
                                rows: rowsList,
                                navigationMode: _navigationMode,
                                onPlantSelected: (newPlantId) {
                                  if (newPlantId != null) {
                                    final newSelectedPlant = plantsList
                                        .firstWhere((p) => p.id == newPlantId);
                                    setState(() {
                                      selectedPlant = newPlantId;
                                      selectedRow =
                                          newSelectedPlant.parentRowName;
                                    });
                                  }
                                },
                                onNavigationModeChanged: (newMode) {
                                  setState(() {
                                    _navigationMode = newMode;
                                    // Potentially re-evaluate selectedPlant if it's no longer valid in the new mode
                                    // For now, just updating the mode.
                                  });
                                },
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
                  child: Text(
                      AppLocalizations.of(context)!.addMultipleMeasurements)),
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
                  snapshot.data![2]),
            );
          },
        ));
  }

  List<FormItemTypeConverter> getFormItemTypeConverters() {
    var converters = <FormItemTypeConverter>[
      FormItemTypeConverter(
          "valuetype", 11, "value", BBCH_WHEEL_STATE_ITEMS, "intwheelslider"),
      FormItemTypeConverter("valuetype", 7, "value", null, "tapcounter"),
      FormItemTypeConverter("valuetype", 12, "value", null, "tapcounter"),
      FormItemTypeConverter("valuetype", 13, "value", null, "tapcounter"),
      FormItemTypeConverter("valuetype", 14, "value", null, "tapcounter"),
    ];

    return converters;
  }
}
