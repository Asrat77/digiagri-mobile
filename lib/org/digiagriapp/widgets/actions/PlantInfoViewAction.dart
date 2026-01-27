import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:flutter/material.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class PlantInfoViewAction extends AbstractToolbarAction {
  @override
  String getName(
    BuildContext context,
  ) {
    return AppLocalizations.of(context)!.info;
  }

  String getFemTabName() {
    return "Info";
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

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getPlantData(context, projectState, selectionState),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getPlantData(BuildContext context,
      FemProjectState projectState, FemSelectionState selectionState) async {
    var _isLandscape = ScreenUtilities.isLandscape(context);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    var farm = selectionState.farm;
    var field = selectionState.field!;
    var subfield = selectionState.subfield;
    var row = selectionState.row;
    var plant = selectionState.plant;
    Map actives_number = {};

    Map<String, dynamic> errorMap = {};

    var backgroundMap = await FemMaps.getMapFromPreferences();

    List<FieldPlant> plants = await femApi.getPlants(farm.id, field.id,
        subfieldId: subfield?.id,
        rowId: row?.id,
        plantId: plant?.id,
        error: errorMap);

    if (plants.length != 1) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unabletoLoadData);
    }
    // get all plants for the field
    var myplant = plants[0];
    var plantgeom = myplant.geom;
    var color;
    if (myplant.uneven_aged != null && myplant.uneven_aged!) {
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
                    onTap: () async {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => GenericFormView(
                                FemFormNames.PLANTS, plant!.id!),
                          ));
                    },
                    child: Row(children: [
                      Container(
                          decoration: new BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          width: 38,
                          height: 38,
                          child: myplant.icon != null
                              ? SvgPicture.asset(
                                  'assets/plant_icons/${myplant.icon}',
                                  colorFilter:
                                      ColorFilter.mode(color, BlendMode.srcIn),
                                )
                              : Icon(MdiIcons.leaf, color: color)),
                      Container(
                        width: 5,
                      ),
                      Text(
                        myplant.getLabel(),
                        style: TextStyle(
                            color: FemColors.mainDecorations,
                            backgroundColor: FemColors.mainBackground),
                      )
                    ])))));
    List<Marker> points = [marker];

    var env = LatLngBoundsExt.fromCoordinate(
            LatLngExt.fromLatLng(location).toCoordinate(), 0.001)
        .toEnvelope();
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);

    var fmap = CenterableMap();
    fmap.setInitParameters(
      maxZoom: 25,
      initBounds: env,
      canRotate: mapRotation!,
    );
    fmap.addPostLayer(backgroundMap);
    fmap.addPostLayer(
        MarkerLayer(key: ValueKey("FEM_PLANTS_LAYER"), markers: points));
    fmap.addPostLayer(GpsPositionLayer());

    errorMap = {};
    bool? allInfo =
        await GpPreferences().getBoolean(FemApi.APP_ALL_INFO, false);

    var map = Container(
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: fmap,
    );
    var infoList = [];
    if (allInfo!) {
      String fieldview = field.name;
      if (farm.short_code != null) {
        fieldview += " (${farm.short_code})";
      } else {
        fieldview += " (${farm.name})";
      }
      infoList += [
        [
          AppLocalizations.of(context)!.fieldName,
          fieldview,
          MdiIcons.formatTitle
        ],
        if (subfield != null)
          [
            AppLocalizations.of(context)!.subfieldName,
            subfield.name,
            MdiIcons.formatTitle
          ],
        if (row != null)
          [
            AppLocalizations.of(context)!.rowName,
            row.name,
            MdiIcons.formatTitle
          ],
      ];
    }
    infoList += [
      if (plant?.name != null)
        if (plant!.name!.isNotEmpty)
          [
            AppLocalizations.of(context)!.plantName,
            plant.name,
            MdiIcons.formatTitle
          ],
      if (plant?.labelname != null)
        if (plant!.labelname!.isNotEmpty)
          [
            AppLocalizations.of(context)!.plantLabel,
            plant.labelname,
            MdiIcons.formatTitle
          ],
    ];
    for (MapEntry entry in plant!.activesMap.entries) {
      if (!entry.key.contains("_id") &&
          entry.value != null &&
          entry.value.isNotEmpty) {
        String label = entry.key.replaceAll("_", " ");
        actives_number[label] = entry.value.length;
        var icon = MdiIcons.sprout;
        infoList.add([label.toCapitalized(), entry.value.join("\n"), icon]);
      }
    }
    infoList += [
      ["ID", plant.id, MdiIcons.identifier],
      if (plant.thesisName != null)
        if (plant.thesisName!.isNotEmpty)
          [
            AppLocalizations.of(context)!.thesis,
            plant.thesisName,
            MdiIcons.microscope
          ],
      if (plant.experimentName != null)
        if (plant.experimentName!.isNotEmpty)
          [
            AppLocalizations.of(context)!.experiment,
            plant.experimentName,
            MdiIcons.microscope
          ],
    ];

    for (MapEntry entry in plant.lastsMap.entries) {
      if (!entry.key.contains("_id")) {
        String label = entry.key.replaceAll("_", " ");
        var icon = MdiIcons.information;
        if (entry.key.contains("operation")) {
          icon = MdiIcons.cog;
        } else if (entry.key.contains("treatment")) {
          icon = MdiIcons.spray;
        } else if (entry.key.contains("irrigation")) {
          icon = MdiIcons.waterPump;
        } else if (entry.key.contains("observation")) {
          icon = MdiIcons.binoculars;
        } else if (entry.key.contains("measure")) {
          icon = MdiIcons.rulerSquareCompass;
        }
        infoList.add([label.toCapitalized(), entry.value, icon]);
      }
    }
    for (MapEntry entry in plant.statsMap.entries) {
      if (entry.value != null && entry.value > 0) {
        String label = entry.key.replaceAll("_", " ");
        var icon = MdiIcons.information;
        if (entry.key.contains("plant")) {
          icon = MdiIcons.tree;
        } else if (entry.key.contains("row")) {
          icon = MdiIcons.landRowsHorizontal;
        } else if (entry.key.contains("subfield")) {
          icon = MdiIcons.landPlots;
        }
        infoList.add([label.toCapitalized(), entry.value, icon]);
      }
    }
    if (plant.note != null && plant.note != "")
      infoList.add([
        AppLocalizations.of(context)!.note,
        plant.note,
        MdiIcons.information
      ]);
    var infoTiles = infoList
        .map((e) => actives_number.containsKey(e[0])
            ? ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString(),
                    nlines: actives_number[e[0]]),
              )
            : ListTile(
                leading: Icon(e[2] as IconData,
                    size: 50, color: FemColors.mainDecorations),
                title: FemUI.getListTileTitle(e[0] as String),
                subtitle: FemUI.getListTileText(e[1].toString()),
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
          getEditButton(context, plant)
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
        getEditButton(context, plant),
      ]);
    }
  }

  Align getEditButton(BuildContext context, FieldPlant plant) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FloatingActionButton(
          tooltip: AppLocalizations.of(context)!.editPlant,
          onPressed: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericFormView(
                    FemFormNames.PLANTS,
                    plant.id!,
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
