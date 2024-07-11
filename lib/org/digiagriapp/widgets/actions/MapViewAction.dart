import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/FieldPage.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MapViewAction extends AbstractToolbarAction {
  @override
  String getName() {
    return "Map View";
  }

  @override
  bool canAddNew() {
    return false;
  }

  @override
  Widget getViewWidget(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.data == null) {
          return SmashCircularProgress(label: "Loading data...");
        }

        Widget map = projectSnap.data! as Widget;

        return map;
      },
      future: getMaps(context, projectState, selectionState.farm.id),
    );
  }

  bool polygonContains(LatLng point, List<LatLng> points) {
    int intersectCount = 0;
    for (int j = 0; j < points.length - 1; j++) {
      LatLng vertex1 = points[j];
      LatLng vertex2 = points[j + 1];

      // Check if the point is within the y bounds of the edge
      if ((vertex1.latitude > point.latitude) !=
              (vertex2.latitude > point.latitude) &&
          point.longitude <
              (vertex2.longitude - vertex1.longitude) *
                      (point.latitude - vertex1.latitude) /
                      (vertex2.latitude - vertex1.latitude) +
                  vertex1.longitude) {
        intersectCount++;
      }
    }

    // Check the last edge connecting the last and the first point
    LatLng vertex1 = points.last;
    LatLng vertex2 = points.first;
    if ((vertex1.latitude > point.latitude) !=
            (vertex2.latitude > point.latitude) &&
        point.longitude <
            (vertex2.longitude - vertex1.longitude) *
                    (point.latitude - vertex1.latitude) /
                    (vertex2.latitude - vertex1.latitude) +
                vertex1.longitude) {
      intersectCount++;
    }

    return intersectCount % 2 == 1;
  }

  Future<Widget> getMaps(
      BuildContext context, FemProjectState projectState, int farmId) async {
    var femApi = projectState.getFemApi();
    double multiplier = 0.1;
    double diff_long;
    double diff_lat;
    if (femApi == null) {
      return Container();
    }
    List<Field> fieldsList = await femApi.getFields(farmId);
    List<Polygon> polygons = [];
    JTS.Envelope env = JTS.Envelope.empty();
    for (Field field in fieldsList) {
      var geom = field.geom!;
      List<double> wsen = geom.bbox;
      env.expandToInclude(wsen[0], wsen[1]);
      env.expandToInclude(wsen[2], wsen[3]);
      List<List<List<List<double>>>> coordinates = geom.coordinates;
      List<List<List<double>>> polygonsList = coordinates[0];
      for (List<List<double>> polygonCoords in polygonsList) {
        var pointsList = polygonCoords
            .map((coords) => LatLng(coords[1], coords[0]))
            .toList();
        final poly = Polygon(
          points: pointsList,
          color: FemColors.mainDanger,
          borderColor: FemColors.mainDanger,
          borderStrokeWidth: 5,
        );
        polygons.add(poly);
      }
    }

    diff_lat = (env.getMaxY() - env.getMinY()) * multiplier;
    diff_long = (env.getMaxX() - env.getMinX()) * multiplier;
    var backgroundMap = await FemMaps.getMapFromPreferences();

    var fmap = SmashMapWidget();
    fmap.setInitParameters(
      initBounds: JTS.Envelope.fromCoordinates(
        JTS.Coordinate(env.getMinX() - diff_lat, env.getMinY() - diff_long),
        JTS.Coordinate(env.getMaxX() + diff_lat, env.getMaxY() + diff_long),
      ),
    );
    fmap.addPostLayer(backgroundMap);
    fmap.addPostLayer(PolygonLayer(
      polygons: polygons,
    ));
    fmap.addPostLayer(GpsPositionLayer());

    Map<String, List<List<List<double>>>> fieldPolygonsMap = {};

    for (Field field in fieldsList) {
      var geom = field.geom!;
      List<double> wsen = geom.bbox;
      env.expandToInclude(wsen[0], wsen[1]);
      env.expandToInclude(wsen[2], wsen[3]);
      List<List<List<List<double>>>> coordinates = geom.coordinates;
      List<List<List<double>>> polygonsList = coordinates[0];
      fieldPolygonsMap[field.id.toString()] = polygonsList;
    }

    fmap.setTapHandlers(handleTap: (latLng, doublePoint) async {
      var tappedFieldIds = fieldPolygonsMap.entries.where(
        (element) {
          if (element.value.any((element) => polygonContains(
              latLng, element.map((e) => LatLng(e[1], e[0])).toList()))) {
            return true;
          }
          return false;
        },
      );

      var tappedFields = fieldsList.where(
        (element) => tappedFieldIds.any((e) => e.key == element.id.toString()),
      );

      if (tappedFields.isNotEmpty) {
        FemSelectionState selectionState =
            Provider.of<FemSelectionState>(context, listen: false);
        selectionState.onFieldSelection(tappedFields.first);
        await Navigator.push(
            context, MaterialPageRoute(builder: (context) => FieldPage()));
        selectionState.onFieldSelectionSilently(null);
      }
    });

    // var mapController = MapController();
    // var fmap = FlutterMap(
    //   key: ValueKey("value"),
    //   mapController: mapController,
    //   options: MapOptions(
    //       onMapCreated: (mapController) {
    //         mapController.fitBounds(
    //           LatLngBounds(
    //               LatLng(env.getMinY() - diff_lat, env.getMinX() - diff_long),
    //               LatLng(env.getMaxY() + diff_lat, env.getMaxX() + diff_long)),
    //         );
    //       },
    //       bounds: LatLngBounds(
    //           LatLng(env.getMinY() - diff_lat, env.getMinX() - diff_long),
    //           LatLng(env.getMaxY() + diff_lat, env.getMaxX() + diff_long)),
    //       plugins: [
    //         GpsPositionPlugin(),
    //       ]),
    //   layers: [
    //     backgroundMap,
    //     PolygonLayerOptions(
    //       polygons: polygons,
    //     ),
    //     GpsPositionPluginOption(),
    //   ],
    // );
    return Column(
      children: [
        Container(
            child: Text(AppLocalizations.of(context)!.clickOnAFieldToOpenIt)),
        Expanded(child: fmap),
      ],
    );
  }
}
