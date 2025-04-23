import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/SubfieldPage.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class FieldInfoViewAction extends AbstractToolbarAction {
  @override
  String getName(BuildContext context) {
    return AppLocalizations.of(context)!.info;
  }

  String getFemTabName() {
    return "Info";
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
            projectSnap.connectionState == ConnectionState.waiting ||
            projectSnap.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getFieldData(context, projectState, selectionState),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getFieldData(BuildContext context,
      FemProjectState projectState, FemSelectionState selectionState) async {
    var _isLandscape = ScreenUtilities.isLandscape(context);

    var farm = selectionState.farm;
    var infield = selectionState.field!;

    var femApi = projectState.getFemApi();
    int n_material = 1;
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    // widgets.add(Padding(
    //   padding: const EdgeInsets.all(15.0),
    //   child: FemUI.getTitle("Field: ${field.name} (${field.id})"),
    // ));
    List<Field> fields = await femApi.getFields(farm.id, fieldId: infield.id);
    Field field = fields[0];
    List<Polygon> polygons = [];
    var geom = field.geom!;
    List<double> wsen = geom.bbox;
    List<List<List<List<double>>>> coordinates = geom.coordinates;
    List<List<List<double>>> polygonsList = coordinates[0];
    for (List<List<double>> polygonCoords in polygonsList) {
      var pointsList =
          polygonCoords.map((coords) => LatLng(coords[1], coords[0])).toList();
      final poly = Polygon(
        points: pointsList,
        borderColor: FemColors.mainDanger,
        borderStrokeWidth: 5,
      );
      polygons.add(poly);
    }

    Map<String, dynamic> errorMap = {};
    // get all subfield for the field
    List<SubField> subfields =
        await femApi.getSubfield(farm.id, field.id, error: errorMap);
    List<Polygon> subfield_polygons = [];
    Map<String, List<List<List<double>>>> subfieldPolygonsMap = {};
    for (SubField subfield in subfields) {
      var subgeom = subfield.geom;
      var label = subfield.name;
      if (subgeom != null) {
        List<List<List<double>>> coordinates = subgeom.coordinates;
        List<List<double>> polygonsList = coordinates[0];
        subfieldPolygonsMap[subfield.id.toString()] = coordinates;
        var pointsList =
            polygonsList.map((coords) => LatLng(coords[1], coords[0])).toList();
        final poly = Polygon(
            points: pointsList,
            borderColor: FemColors.mainDangerDark,
            borderStrokeWidth: 2,
            label: label,
            labelStyle: TextStyle(
                backgroundColor: Color.fromARGB(255, 230, 230, 230),
                fontWeight: FontWeight.bold));
        subfield_polygons.add(poly);
      }
    }

    // get images
    var backgroundMap = await FemMaps.getMapFromPreferences();
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    var fmap = CenterableMap();
    fmap.setInitParameters(
      maxZoom: 25,
      initBounds: JTS.Envelope.fromCoordinates(
          JTS.Coordinate(wsen[0], wsen[1]), JTS.Coordinate(wsen[2], wsen[3])),
      canRotate: mapRotation!,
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
    fmap.addPostLayer(GpsPositionLayer());

    // get all rows for the field
    bool? allRows =
        await GpPreferences().getBoolean(FemApi.APP_ALL_ROWS, false);

    if (allRows!) {
      Map<String, dynamic> errorMap = {};
      List<FieldRow> rows =
          await femApi.getRows(farm.id, field.id, error: errorMap);
      List<Polyline> polylines = [];

      for (FieldRow row in rows) {
        var rowgeom = row.geom;
        if (rowgeom != null) {
          List<List<double>> rowcoords = rowgeom.coordinates;
          var pointsList =
              rowcoords.map((coords) => LatLng(coords[1], coords[0])).toList();
          final line = Polyline(
            points: pointsList,
            color: FemColors.mainWarning,
            strokeWidth: 2,
            borderColor: FemColors.grayBackground,
            borderStrokeWidth: 3,
          );
          polylines.add(line);
        }
      }
      fmap.addPostLayer(
          PolylineLayer(key: ValueKey("FEM_ROWS_LAYER"), polylines: polylines));
    }

    bool? allPlants =
        await GpPreferences().getBoolean(FemApi.APP_ALL_PLANTS, false);
    if (allPlants!) {
      // get all plants for the field
      Map<String, dynamic> errorMap = {};
      List<FieldPlant> plants =
          await femApi.getPlants(farm.id, field.id, error: errorMap);
      List<Marker> points = [];
      for (FieldPlant plant in plants) {
        var plantgeom = plant.geom;
        var color;
        if (plant.uneven_aged != null && plant.uneven_aged!) {
          color = FemColors.mainDanger;
        } else {
          color = FemColors.mainDecorations;
        }
        final LatLng location =
            LatLng(plantgeom!.coordinates[1], plantgeom.coordinates[0]);
        final marker = Marker(
          width: 100.0,
          height: 40.0,
          point: location,
          child: ConstrainedBox(
              constraints: BoxConstraints.tight(const Size(1, 1)),
              child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                      // onTap: () async {
                      //   selectionState.onPlantSelection(plant);
                      //   var view = await PlantPage();
                      //   Navigator.push(context,
                      //       MaterialPageRoute(builder: (context) => view));
                      // },
                      child: Row(children: [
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
                                colorFilter:
                                    ColorFilter.mode(color, BlendMode.srcIn),
                              )
                            : Icon(MdiIcons.leaf, color: color)),
                    Container(
                      width: 5,
                    ),
                    Text(
                      plant.getLabel(),
                      style: TextStyle(
                          color: FemColors.mainDecorations,
                          backgroundColor: FemColors.mainBackground),
                    )
                  ])))),
        );
        points.add(marker);
      }
      fmap.addPostLayer(
          MarkerLayer(key: ValueKey("FEM_PLANTS_LAYER"), markers: points));

      errorMap = {};
      List<FieldPole> poles =
          await femApi.getPoles(farm.id, fieldId: field.id, error: errorMap);
      List<Marker> pole_points = [];
      for (FieldPole pole in poles) {
        var polegeom = pole.geom;
        final LatLng location =
            LatLng(polegeom!.coordinates[1], polegeom.coordinates[0]);
        final marker = Marker(
            width: 100.0,
            height: 40.0,
            point: location,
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
        pole_points.add(marker);
      }
      fmap.addPostLayer(
          MarkerLayer(key: ValueKey("FEM_POLES_LAYER"), markers: pole_points));
    }

    fmap.setTapHandlers(handleTap: (latLng, doublePoint) async {
      var tappedFieldIds = subfieldPolygonsMap.entries.where(
        (element) {
          if (element.value.any((element) => polygonContains(
              latLng, element.map((e) => LatLng(e[1], e[0])).toList()))) {
            return true;
          }
          return false;
        },
      );

      var tappedFields = subfields.where(
        (element) => tappedFieldIds.any((e) => e.key == element.id.toString()),
      );

      if (tappedFields.isNotEmpty) {
        FemSelectionState selectionState =
            Provider.of<FemSelectionState>(context, listen: false);
        selectionState.onSubFieldSelection(tappedFields.first);

        FormUrlItemsSetterHelper.setSubFieldSilently(
            context, tappedFields.first.id);
        await Navigator.push(
            context, MaterialPageRoute(builder: (context) => SubfieldPage()));
        selectionState.onSubFieldSelectionSilently(null);
        FormUrlItemsSetterHelper.removeSubFieldSilently(context);
      }
    });

    var map = Column(
      children: [
        Container(
            child:
                Text(AppLocalizations.of(context)!.clickOnASubfieldToOpenIt)),
        Expanded(child: fmap),
      ],
    );

    String fieldview = field.name;
    if (farm.short_code != null) {
      fieldview += " (${farm.short_code})";
    } else {
      fieldview += " (${farm.name})";
    }
    var infoList = [
      [
        AppLocalizations.of(context)!.fieldName,
        fieldview,
        MdiIcons.formatTitle
      ],
      ["ID", field.id, MdiIcons.formatTitle],
    ];
    if (field.activeMaterials != null && field.activeMaterials!.isNotEmpty) {
      n_material = field.activeMaterials!.length;
      infoList.add([
        AppLocalizations.of(context)!.activeMaterials,
        field.activeMaterials!.join("\n"),
        MdiIcons.sprout
      ]);
    }
    infoList += [
      if (field.soilName != null)
        [AppLocalizations.of(context)!.soil, field.soilName, MdiIcons.terrain],
      if (field.managementName != null)
        [
          AppLocalizations.of(context)!.management,
          field.managementName,
          MdiIcons.compost
        ],
      [AppLocalizations.of(context)!.area, field.area, MdiIcons.vectorSquare],
      [
        AppLocalizations.of(context)!.position,
        "Lon: ${field.centroid!.coordinates[0].toStringAsFixed(7)}  Lat: ${field.centroid!.coordinates[1].toStringAsFixed(7)}",
        MdiIcons.crosshairsGps
      ],
    ];
    for (MapEntry entry in field.lastsMap.entries) {
      if (!entry.key.contains("_id")) {
        String label = entry.key.replaceAll("_", " ");
        infoList
            .add([label.toCapitalized(), entry.value, MdiIcons.information]);
      }
    }
    for (MapEntry entry in field.statsMap.entries) {
      if (entry.value != null && entry.value > 0) {
        String label = entry.key.replaceAll("_", " ");
        infoList
            .add([label.toCapitalized(), entry.value, MdiIcons.information]);
      }
    }
    if (field.note != null && field.note != "")
      infoList.add([
        AppLocalizations.of(context)!.note,
        field.note,
        MdiIcons.information
      ]);
    // if (field.material.isNotEmpty) {
    //   if (field.material is String) {
    //     material = ListTile(
    //       leading:
    //           Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
    //       title: FemUI.getListTileTitle(field.material as String),
    //     );
    //   } else {
    //     List<Widget> widgets = field.material.map((d) {
    //       var id = d['id'];
    //       var name = d['text'];
    //       if (d['active'] == true) {
    //         if (_isLargeScreen) {
    //           name = name.toString().split(',')[0];
    //         }
    //         return Row(
    //           children: <Widget>[
    //             Expanded(
    //               flex: 5,
    //               child: FemUI.getListTileText(name),
    //             ),
    //             IconButton(
    //                 onPressed: () async {
    //                   Navigator.push(
    //                       context,
    //                       MaterialPageRoute(
    //                           builder: (context) =>
    //                               MaterialDataPage(farm.id, field, id)));
    //                 },
    //                 icon: Icon(MdiIcons.play))
    //           ],
    //         );
    //       } else {
    //         return Row();
    //       }
    //     }).toList();

    //     material = ListTile(
    //       leading:
    //           Icon(MdiIcons.tree, size: 50, color: FemColors.mainDecorations),
    //       title: FemUI.getListTileTitle('Active cultivars'),
    //       subtitle: Column(
    //         mainAxisSize: MainAxisSize.min,
    //         children: widgets,
    //       ),
    //     );
    //   }
    // }

    // if (field.irrigation.isNotEmpty) {
    //   List<Widget> widgets = field.irrigation.map((d) {
    //     var id = d['id'];
    //     var name = d['text'];
    //     if (d['active'] == true) {
    //       if (_isLargeScreen) {
    //         name = name.toString().split(',')[0];
    //       }
    //       return Row(
    //         children: <Widget>[
    //           Expanded(
    //             flex: 5,
    //             child: FemUI.getListTileText(name),
    //           ),
    //           IconButton(
    //               onPressed: () async {
    //                 Navigator.push(
    //                     context,
    //                     MaterialPageRoute(
    //                         builder: (context) =>
    //                             IrrigationDataPage(farm.id, field, id)));
    //               },
    //               icon: Icon(MdiIcons.play))
    //         ],
    //       );
    //     } else {
    //       return Row();
    //     }
    //   }).toList();

    //   if (widgets.length > 0) {
    //     irrigation = ListTile(
    //       leading: Icon(MdiIcons.waterPump,
    //           size: 50, color: FemColors.mainDecorations),
    //       title: FemUI.getListTileTitle('Active irrigations'),
    //       subtitle: Column(
    //         mainAxisSize: MainAxisSize.min,
    //         children: widgets,
    //       ),
    //     );
    //   }
    // }

    var infoTiles = infoList
        .map((e) => e[0] == "Active materials"
            ? ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle:
                    FemUI.getListTileText(e[1].toString(), nlines: n_material),
                visualDensity: VisualDensity(horizontal: 0, vertical: 2),
              )
            : ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString()),
                visualDensity: VisualDensity(horizontal: 0, vertical: 2),
              ))
        .toList();
    // if (material != null) {
    //   infoTiles.add(material);
    // }
    // if (irrigation != null) {
    //   infoTiles.add(irrigation);
    // }

    var infoCard = Container(
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: ListView(
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        children: infoTiles,
      ),
    );

    if (_isLandscape) {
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
                    child: map,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: infoCard,
                ),
              ],
            ),
          ),
          getEditButton(context, field)
        ]),
      );
    } else {
      return Stack(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: infoCard,
                ),
              ),
              Expanded(
                flex: 1,
                child: map,
              ),
            ],
          ),
        ),
        getEditButton(context, field),
      ]);
    }
  }

  Align getEditButton(BuildContext context, Field field) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FloatingActionButton(
          tooltip: AppLocalizations.of(context)!.editField,
          onPressed: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericFormView(
                    FemFormNames.FIELDS,
                    field.id!,
                    canEdit: true,
                    editMode: true,
                  ),
                ));
            GenericReloader provider =
                Provider.of<GenericReloader>(context, listen: false);
            provider.reload();
          },
          child: Icon(
            MdiIcons.pencil,
            color: FemColors.mainBackground,
            size: 36,
          ),
        ),
      ),
    );
  }
}
