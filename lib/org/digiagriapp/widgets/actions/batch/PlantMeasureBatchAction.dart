import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/DataFunctions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class PlantMeasureBatchAction extends StatefulWidget {
  const PlantMeasureBatchAction({Key? key}) : super(key: key);

  @override
  PlantMeasureBatchActionState createState() => PlantMeasureBatchActionState();
}

class PlantMeasureBatchActionState extends State<PlantMeasureBatchAction> {
  List<int> selectedPlants = [];
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;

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
  }

  Future<Widget> _getFieldData(
      BuildContext context,
      FemProjectState projectState,
      Farm farm,
      Field infield,
      List<Field> fields,
      List<FieldPlant> plants) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    Field field = fields.firstWhere((f) => f.id == infield.id);
    var geom = field.geom!;
    List<double> wsen = geom.bbox;
    var backgroundMap = await FemMaps.getMapFromPreferences();

    final markers = plants.map((plant) {
      return Marker(
        width: 38.0,
        height: 66.0,
        point: LatLng(plant.geom!.coordinates[1], plant.geom!.coordinates[0]),
        builder: (ctx) => MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  if (selectedPlants.contains(plant.id)) {
                    selectedPlants.remove(plant.id);
                  } else {
                    selectedPlants.add(plant.id!);
                  }
                });
              },
              child: Column(
                children: [
                  Container(
                    decoration: new BoxDecoration(
                      color: selectedPlants.contains(plant.id)
                          ? FemColors.mainDecorations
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
                                    : FemColors.mainDecorations,
                                BlendMode.srcIn),
                          )
                        : Icon(
                            MdiIcons.leaf,
                            color: selectedPlants.contains(plant.id)
                                ? FemColors.mainBackground
                                : FemColors.mainDecorations,
                          ),
                  ),
                  Container(
                    height: 8,
                  ),
                  Text(
                    plant.getLabel(),
                    style: TextStyle(
                      color: selectedPlants.contains(plant.id)
                          ? FemColors.mainBackground
                          : FemColors.mainDecorations,
                      backgroundColor: selectedPlants.contains(plant.id)
                          ? FemColors.mainDecorations
                          : Colors.white,
                    ),
                  )
                ],
              ),
            )),
      );
    }).toList();

    var fmap = SmashMapWidget();
    fmap.setInitParameters(
      maxZoom: 25,
      initBounds: JTS.Envelope.fromCoordinates(
          JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
    );
    fmap.addPostLayer(backgroundMap);
    fmap.addPostLayer(GpsPositionLayer());
    fmap.addPostLayer(MarkerLayer(markers: markers));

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
                                            "${plants.firstWhere((p) => p.id == plantId).getLabel()} (${plants.firstWhere((p) => p.id == plantId).id!})"),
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
              Visibility(
                  visible: selectedPlants.isNotEmpty,
                  child: IconButton(
                      onPressed: () async {
                        Future.wait([
                          DataFunctions.getSubfieldsFunction(context),
                          DataFunctions.getRowsFunction(context),
                          DataFunctions.getPlantsFunction(context)
                        ]).then((value) => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GenericFormView(
                                FemFormNames.MEASURE,
                                -1,
                                canEdit: true,
                                initialData: Map<String, dynamic>.from({
                                  "plant": [selectedPlants[0]],
                                  "field": [selectionState.field!.id],
                                  "subfield": selectionState.subfield != null
                                      ? [selectionState.subfield!.id]
                                      : null,
                                }),
                                sequentialPlantList: selectedPlants,
                              ),
                            )));
                      },
                      icon: Icon(MdiIcons.pageNext)))
            ],
          ),
        ),
        body: FutureBuilder<List>(
          future: Future.wait([fields, plants]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return SmashCircularProgress(label: "Loading data...");
            }

            return FutureBuilder(
              builder: (context, projectSnap) {
                if (projectSnap.hasError) {
                  return SmashUI.errorWidget(projectSnap.error.toString());
                } else if (projectSnap.connectionState ==
                        ConnectionState.none ||
                    projectSnap.data == null) {
                  return SmashCircularProgress(label: "Loading data...");
                }

                Widget widget = projectSnap.data! as Widget;

                return widget;
              },
              future: _getFieldData(context, projectState, selectionState.farm,
                  selectionState.field!, snapshot.data![0], snapshot.data![1]),
            );
          },
        ));
  }
}
