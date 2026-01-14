import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/FieldPage.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';

class MapViewAction extends AbstractToolbarAction {
  @override
  String getName(
    BuildContext context,
  ) {
    return AppLocalizations.of(context)!.map;
  }

  String getFemTabName() {
    return FemFormNames.FIELDS_MAP;
  }

  @override
  bool canAddNew() {
    return true;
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
            projectSnap.connectionState == ConnectionState.waiting ||
            projectSnap.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        Widget map = projectSnap.data! as Widget;

        return map;
      },
      future: getMaps(context, projectState, selectionState.farm.id!),
    );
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
      var label = field.name;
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
            borderColor: FemColors.mainDanger,
            borderStrokeWidth: 5,
            label: label,
            labelStyle: TextStyle(
              color: Color.fromARGB(255, 50, 50, 50),
              backgroundColor: Color.fromARGB(255, 250, 250, 250),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ));
        polygons.add(poly);
      }
    }

    diff_lat = (env.getMaxY() - env.getMinY()) * multiplier;
    diff_long = (env.getMaxX() - env.getMinX()) * multiplier;
    var backgroundMap = await FemMaps.getMapFromPreferences();
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    var fmap = CenterableMap();
    fmap.setInitParameters(
      initBounds: JTS.Envelope.fromCoordinates(
        JTS.Coordinate(env.getMinX() - diff_lat, env.getMinY() - diff_long),
        JTS.Coordinate(env.getMaxX() + diff_lat, env.getMaxY() + diff_long),
      ),
      canRotate: mapRotation!,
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
        FormUrlItemsSetterHelper.setFieldSilently(
            context, tappedFields.first.id);
        await Navigator.push(
            context, MaterialPageRoute(builder: (context) => FieldPage()));
        selectionState.onFieldSelectionSilently(null);
        FormUrlItemsSetterHelper.removeFieldSilently(context);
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
