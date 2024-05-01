import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:DigiAgriApp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:flutter_map/plugin_api.dart';

class PlantDeathsBathAction extends StatefulWidget {
  const PlantDeathsBathAction({Key? key}) : super(key: key);

  @override
  PlantDeathsBathActionState createState() => PlantDeathsBathActionState();
}

class PlantDeathsBathActionState extends State<PlantDeathsBathAction> {
  Future<Widget> _getFieldData(BuildContext context,
      FemProjectState projectState, Farm farm, Field infield) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }
    List<Field> fields = await femApi.getFields(farm.id, fieldId: infield.id);
    Field field = fields[0];
    List<Polygon> polygons = [];
    var geom = field.geom!;
    List<double> wsen = geom.bbox;
    var backgroundMap = await FemMaps.getMapFromPreferences();
    List<Polygon> subfield_polygons = [];
    List<Polyline> polylines = [];

    var fmap = SmashMapWidget();
    fmap.setInitParameters(
      maxZoom: 25,
      initBounds: JTS.Envelope.fromCoordinates(
          JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
    );
    fmap.addPostLayer(backgroundMap);
    fmap.addPostLayer(PolygonLayer(
      key: ValueKey("FEM_FIELDS_LAYER"),
      polygons: polygons,
    ));
    fmap.addPostLayer(PolygonLayer(
      key: ValueKey("FEM_SUBFIELDS_LAYER"),
      polygons: subfield_polygons,
    ));
    fmap.addPostLayer(
        PolylineLayer(key: ValueKey("FEM_ROWS_LAYER"), polylines: polylines));
    fmap.addPostLayer(GpsPositionLayer());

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
                child: Text("Form here"),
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
              const Text("Report plant deaths"),
            ],
          ),
        ),
        body: FutureBuilder(
          builder: (context, projectSnap) {
            if (projectSnap.hasError) {
              return SmashUI.errorWidget(projectSnap.error.toString());
            } else if (projectSnap.connectionState == ConnectionState.none ||
                projectSnap.data == null) {
              return SmashCircularProgress(label: "Loading data...");
            }

            Widget widget = projectSnap.data! as Widget;

            return widget;
          },
          future: _getFieldData(context, projectState, selectionState.farm,
              selectionState.field!),
        ));
  }
}
