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

    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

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
                          "plant": [plant.id!],
                          "field": [selectionState.field!.id],
                          "subfield": selectionState.subfield != null
                              ? [selectionState.subfield!.id]
                              : null,
                        }),
                      ),
                    )));
              },
              child: Column(
                children: [
                  Container(
                    decoration: new BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    width: 38,
                    height: 38,
                    child: plant.icon != null
                        ? SvgPicture.asset(
                            'assets/plant_icons/${plant.icon}',
                            colorFilter: ColorFilter.mode(
                                FemColors.mainDecorations, BlendMode.srcIn),
                          )
                        : Icon(
                            MdiIcons.leaf,
                            color: FemColors.mainDecorations,
                          ),
                  ),
                  Container(
                    height: 8,
                  ),
                  Text(
                    plant.getLabel(),
                    style: TextStyle(
                      color: FemColors.mainDecorations,
                      backgroundColor: Colors.white,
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
      child: Stack(children: [Center(child: fmap)]),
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
          future: Future.wait([fields, plants]),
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
              future: _getFieldData(context, projectState, selectionState.farm,
                  selectionState.field!, snapshot.data![0], snapshot.data![1]),
            );
          },
        ));
  }
}
