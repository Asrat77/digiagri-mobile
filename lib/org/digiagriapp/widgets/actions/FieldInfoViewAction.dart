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

    Widget map = Expanded(child: fmap);

    bool? allPlants =
        await GpPreferences().getBoolean(FemApi.APP_ALL_PLANTS, false);
    if (allPlants!) {
      Map<String, dynamic> errorMapPlants = {};
      List<FieldPlant> plants =
          await femApi.getPlants(farm.id, field.id, error: errorMapPlants);

      Map<String, dynamic> errorMapPoles = {};
      List<FieldPole> poles = await femApi.getPoles(farm.id,
          fieldId: field.id, error: errorMapPoles);

      final plantData = plants;
      final poleData = poles;

      final Map<String, Color> _criteriaColorMap = {};
      Color _getColorForCriteria(String criteriaValue) {
        if (!_criteriaColorMap.containsKey(criteriaValue)) {
          final hash = criteriaValue.hashCode;
          Color color =
              Color((hash & 0x00FFFFFF) | 0xFF000000); // Base color from hash

          int r = color.red;
          int g = color.green;
          int b = color.blue;

          // Check if the color is "too red" (high R, low G, low B)
          bool isTooRed = r > 200 && g < 100 && b < 100;
          // Check if the color is "too green" (high G, low R, low B)
          bool isTooGreen = g > 200 && r < 100 && b < 100;

          if (isTooRed) {
            // Remap to a bluish/purplish color
            // Ensure low red and green, high blue
            int newR = (hash % 100); // 0-99
            int newG = ((hash >> 4) % 100); // 0-99
            int newB = 155 + ((hash >> 8) % 100); // 155-254
            color = Color.fromARGB(255, newR, newG, newB);
          } else if (isTooGreen) {
            // Remap to an orangish/yellowish color
            // Ensure high red, mid green, low blue
            int newR = 155 + ((hash >> 8) % 100); // 155-254
            int newG = 100 + (hash % 100); // 100-199
            int newB = ((hash >> 4) % 100); // 0-99
            color = Color.fromARGB(255, newR, newG, newB);
          }
          _criteriaColorMap[criteriaValue] = color.withOpacity(1.0);
        }
        return _criteriaColorMap[criteriaValue]!;
      }

      String _selectedColoringCriteria = "None";
      List<String> _coloringOptions = ["None", "Thesis", "Material"];
      bool _isLegendVisible =
          false; // Initialize legend visibility state, start hidden

      var mapAndDropdownSection = StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          List<Marker> plantMarkers = [];
          if (allPlants) {
            for (FieldPlant plant in plantData) {
              var plantgeom = plant.geom;
              Color backgroundColor;
              Color foregroundColor;

              // Determine foregroundColor based on uneven_aged status
              if (plant.uneven_aged != null && plant.uneven_aged!) {
                foregroundColor = FemColors.mainDanger;
              } else {
                foregroundColor = FemColors.mainDecorations;
              }

              switch (_selectedColoringCriteria) {
                case "Thesis":
                  String? thesisName = plant.thesisName;

                  if (thesisName == null || thesisName.isEmpty) {
                    backgroundColor = Colors.white;
                  } else {
                    backgroundColor = _getColorForCriteria(thesisName);
                  }
                  break;
                case "Material":
                  String materialName =
                      plant.activeMaterials?.isNotEmpty ?? false
                          ? plant.activeMaterials!.first
                          : "Unknown Material";

                  if (materialName == "Unknown Material") {
                    backgroundColor = Colors.white;
                  } else {
                    backgroundColor = _getColorForCriteria(materialName);
                  }
                  break;
                case "None":
                default:
                  backgroundColor = Colors.white; // Default background
                  // foregroundColor is already set based on uneven_aged
                  break;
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
                            child: Row(children: [
                          Container(
                              decoration: new BoxDecoration(
                                color: backgroundColor,
                                shape: BoxShape.circle,
                              ),
                              width: 38,
                              height: 38,
                              child: plant.icon != null
                                  ? SvgPicture.asset(
                                      'assets/plant_icons/${plant.icon}',
                                      colorFilter: ColorFilter.mode(
                                          foregroundColor, BlendMode.srcIn),
                                    )
                                  : Icon(MdiIcons.leaf,
                                      color: foregroundColor)),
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
              plantMarkers.add(marker);
            }
          }

          List<Marker> poleMarkers = [];
          if (allPlants) {
            for (FieldPole pole in poleData) {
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
                          width: 50,
                          height: 50,
                          child:
                              Icon(MdiIcons.minusThick, color: Colors.grey))));
              poleMarkers.add(marker);
            }
          }

          if (allPlants) {
            fmap.addPostLayer(MarkerLayer(
                key: ValueKey("FEM_PLANTS_LAYER"), markers: plantMarkers));
            fmap.addPostLayer(MarkerLayer(
                key: ValueKey("FEM_POLES_LAYER"), markers: poleMarkers));
          }

          // Pass coloring options and handlers to CenterableMap
          fmap.setExternalControls(
            coloringOptions: allPlants ? _coloringOptions : null,
            selectedColoringCriteria:
                allPlants ? _selectedColoringCriteria : null,
            colorByText: AppLocalizations.of(context)!.colorBy,
            clickToOpenText:
                AppLocalizations.of(context)!.clickOnASubfieldToOpenIt,
            onColoringCriteriaChanged: allPlants
                ? (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedColoringCriteria = newValue;
                        _criteriaColorMap.clear();
                        if (newValue == "None") {
                          _isLegendVisible = false; // Hide legend if "None"
                        } else {
                          _isLegendVisible =
                              true; // Show legend for other criteria
                        }
                      });
                      fmap.triggerRebuild(
                          context); // Trigger map rebuild to update layers
                    }
                  }
                : null,
            currentLegendVisibility: allPlants ? _isLegendVisible : false,
            onToggleLegend: allPlants
                ? () {
                    setState(() {
                      _isLegendVisible = !_isLegendVisible;
                    });
                  }
                : null,
          );

          return Column(
            children: [
              Expanded(child: fmap),
              if (_isLegendVisible && // Check visibility state
                  _selectedColoringCriteria != "None" &&
                  _criteriaColorMap.isNotEmpty)
                Container(
                  constraints: BoxConstraints(maxHeight: 120),
                  padding:
                      EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: FemColors.mainDecorations, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_selectedColoringCriteria} ${AppLocalizations.of(context)!.legend}:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Expanded(
                        child: SingleChildScrollView(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final entries =
                                  _criteriaColorMap.entries.toList();
                              final int totalItems = entries.length;
                              final int itemsPerColumn =
                                  (totalItems / 2).ceil();

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // First column
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: entries
                                          .take(itemsPerColumn)
                                          .map((entry) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 2.0),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 20,
                                                height: 20,
                                                decoration: BoxDecoration(
                                                  color: entry.value,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              SizedBox(width: 6),
                                              Expanded(
                                                flex: 1,
                                                child: Text(
                                                  entry.key,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                  // Second column
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: entries
                                          .skip(itemsPerColumn)
                                          .map((entry) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 2.0),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 20,
                                                height: 20,
                                                decoration: BoxDecoration(
                                                  color: entry.value,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              SizedBox(width: 6),
                                              Expanded(
                                                flex: 1,
                                                child: Text(
                                                  entry.key,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      );

      map = mapAndDropdownSection;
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
