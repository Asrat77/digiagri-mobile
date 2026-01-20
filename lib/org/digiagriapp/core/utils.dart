// ignore_for_file: constant_identifier_names

import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:DigiAgriApp/main.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/CacheHandler.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/SelectExperimentThesisDialog.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/about.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantCopyMaterial.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantLabelFromFileAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantLabelMoveAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantDeathsBatchAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantLabelBatchAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantMeasureBatchAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantObservationBatchAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantOperationBatchAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/settings.dart';
import 'package:dart_hydrologis_utils/dart_hydrologis_utils.dart'
    hide TextStyle;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geoimage/geoimage.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

const APP_NAME = "DigiAgriApp";

class FemMaps {
  static final KEY_BACKGROUND_MAP = "FEM_KEY_BACKGROUND_MAP";
  static var BACKGROUND_MAPS = {
    "ESRI Satellite": TileLayer(
        urlTemplate:
            "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
        additionalOptions: {'attribution': 'Tiles &copy; Esri &mdash;'}),
    "OpenStreetMap": TileLayer(
        urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
        additionalOptions: {'attribution': '© OpenStreetMap contributors'},
        userAgentPackageName: 'org.digiagriapp'),
    "Sentinel cloudfree": TileLayer(
      wmsOptions: WMSTileLayerOptions(
        baseUrl: 'https://{s}.s2maps-tiles.eu/wms/?',
        layers: ['s2cloudless-2020_3857'],
      ),
      subdomains: const ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'],
      additionalOptions: {'attribution': 'Sentinel-2 by EOX GMBH'},
    ),
  };

  static var DEFAULT_BACKGROUND_MAP =
      BACKGROUND_MAPS[FemApi.DEFAULT_BACKGROUND_MAP_NAME];

  static TileLayer getMap(String name) {
    var map = BACKGROUND_MAPS[name] ?? DEFAULT_BACKGROUND_MAP;
    return map!;
  }

  static Future<TileLayer> getMapFromPreferences() async {
    String? name = await GpPreferences().getString(
        FemMaps.KEY_BACKGROUND_MAP, FemApi.DEFAULT_BACKGROUND_MAP_NAME);

    var customMaps;
    try {
      customMaps =
          jsonDecode(await GpPreferences().getString("customMaps") ?? "");
    } catch (e) {
      customMaps = [];
    }

    if (customMaps.any((element) => element["name"] == name)) {
      var map = (jsonDecode(await GpPreferences().getString("customMaps") ?? "")
              as List)
          .firstWhere((element) => element["name"] == name);

      return map["isTms"]
          ? TileLayer(
              tms: true,
              urlTemplate: map["url"],
              subdomains: map["subdomains"].split(","),
            )
          : TileLayer(
              wmsOptions: WMSTileLayerOptions(
                baseUrl: "${map["url"]}?",
                layers: map["layers"].split(","),
                format: map["format"],
                version: map["version"],
                crs: map["epsg"] == "3857" ? Epsg3857() : Epsg4326(),
              ),
              subdomains: map["subdomains"].split(","),
            );
    }
    return BACKGROUND_MAPS[name] ?? DEFAULT_BACKGROUND_MAP!;
  }
}

class FemPreferencesKeys {
  static const KEY_FEMSERVER_SERVER_ALLOW_SELFCERTIFICATE =
      'KEY_FEMSERVER_SERVER_ALLOW_SELFCERTIFICATE';
}

class FemDefaultConfig {
  static const userName = "your user";
  static const password = "your pwd";
  static const url = "https://yourserver/";
  static bool allPlants = false;
  static bool subfieldPlants = false;
  static bool allCharts = true;
  static bool expandCollapsable = false;
  static bool allInfo = true;
  static bool mapRotation = false;
  static const chartDays = 7;
  static const firstWindow = "list";
  static const rowFilter = "multi";
}

class FemUI {
  static const double IMAGES_WIDTH_PERC = 7.0;
  static const double MAX_DETAILPAGE_PANELS_HEIGHT = 600;

  static Text getTitle(title) {
    return Text(
      title,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: FemColors.titleColor,
          fontWeight: FontWeight.bold,
          fontSize: 36),
    );
  }

  static Text getTabText(title) {
    return Text(
      title,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: FemColors.mainDecorations,
          fontWeight: FontWeight.bold,
          fontSize: 22),
    );
  }

  static Widget getBottomBarText(String title) {
    return Text(
      title,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: FemColors.mainBackground,
          fontWeight: FontWeight.bold,
          fontSize: 24),
    );
  }

  static Text getChartTitle(title) {
    return Text(
      title,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: FemColors.titleColor,
          fontWeight: FontWeight.bold,
          fontSize: 26),
    );
  }

  static Text getChartSubTitle(title) {
    return Text(
      title,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: FemColors.titleColor,
          fontWeight: FontWeight.normal,
          fontStyle: FontStyle.italic,
          fontSize: 20),
    );
  }

  static Text getListTileTitle(title) {
    return Text(
      title,
      textAlign: TextAlign.start,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: FemColors.titleColor,
          fontWeight: FontWeight.normal,
          fontStyle: FontStyle.italic,
          fontSize: 18),
    );
  }

  static Text getListTileText(title, {nlines = null}) {
    if (nlines != null) {
      return Text(
        title,
        textAlign: TextAlign.start,
        overflow: TextOverflow.visible,
        style: TextStyle(
            color: FemColors.titleColor,
            fontWeight: FontWeight.normal,
            fontSize: 24,
            height: 1.5),
        maxLines: nlines,
      );
    } else {
      return Text(
        title,
        textAlign: TextAlign.start,
        overflow: TextOverflow.visible,
        style: TextStyle(
            color: FemColors.titleColor,
            fontWeight: FontWeight.normal,
            fontSize: 24),
      );
    }
  }

  static Text getChartTooltipText(str) {
    return Text(
      str,
      textAlign: TextAlign.center,
      style: TextStyle(
          color: FemColors.titleColor,
          fontWeight: FontWeight.normal,
          fontSize: 18),
    );
  }

  static List<Widget> getDrawerTilesList(BuildContext context) {
    double iconSize = SmashUI.MEDIUM_ICON_SIZE;
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    Color c = FemColors.mainDecorations;
    return [
      Visibility(
          visible: selectionState.field != null,
          child: Column(children: [
            ListTile(
              leading: Icon(
                MdiIcons.binoculars,
                color: c,
                size: iconSize,
              ),
              title: SmashUI.normalText(
                AppLocalizations.of(context)!.addObservationToPlants,
                bold: true,
                color: c,
              ),
              onTap: () async {
                var errorMap = <String, dynamic>{};

                FemProjectState femProjectState =
                    Provider.of<FemProjectState>(context, listen: false);
                var femApi = femProjectState.getFemApi();
                var adversitys = await femApi!.getAdversitys(error: errorMap);

                Map<String, Adversity> name2TypeMap = adversitys!
                    .asMap()
                    .map((index, type) => MapEntry(type.name!, type));
                List<String> items = name2TypeMap.keys.toList();
                var selected = await SmashDialogs.showSingleChoiceDialog(
                    context, "Select adversity", items);
                if (selected == null) {
                  return;
                }

                var adversity = name2TypeMap[selected];

                Navigator.of(context).pop();
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            PlantObservationBatchAction(adversity!)));
              },
            ),
            ListTile(
              leading: Icon(
                MdiIcons.cog,
                color: c,
                size: iconSize,
              ),
              title: SmashUI.normalText(
                AppLocalizations.of(context)!.addOperationToPlants,
                bold: true,
                color: c,
              ),
              onTap: () async {
                var errorMap = <String, dynamic>{};

                FemProjectState femProjectState =
                    Provider.of<FemProjectState>(context, listen: false);
                var femApi = femProjectState.getFemApi();
                var operationTypes =
                    await femApi!.getOperationTypes(error: errorMap);

                Map<String, OperationType> name2TypeMap = operationTypes!
                    .asMap()
                    .map((index, type) => MapEntry(type.name!, type));
                List<String> items = name2TypeMap.keys.toList();
                var selected = await SmashDialogs.showSingleChoiceDialog(
                    context, "Select operation type", items);
                if (selected == null) {
                  return;
                }

                var operationType = name2TypeMap[selected];

                Navigator.of(context).pop();
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            PlantOperationBatchAction(operationType!)));
              },
            ),
            ListTile(
              leading: Icon(
                MdiIcons.rulerSquareCompass,
                color: c,
                size: iconSize,
              ),
              title: SmashUI.normalText(
                AppLocalizations.of(context)!.addMeasurementsToPlant,
                bold: true,
                color: c,
              ),
              onTap: () async {
                var errorMap = <String, dynamic>{};

                FemProjectState femProjectState =
                    Provider.of<FemProjectState>(context, listen: false);
                var femApi = femProjectState.getFemApi();
                var measureTypes =
                    await femApi!.getMeasureTypes(error: errorMap);

                Map<String, MeasureType> name2TypeMap = measureTypes!
                    .asMap()
                    .map((index, type) => MapEntry(type.name!, type));
                List<String> items = name2TypeMap.keys.toList();
                var selected = await SmashDialogs.showSingleChoiceDialog(
                    context, "Select measuretype", items);
                if (selected == null) {
                  return;
                }

                var measureType = name2TypeMap[selected];
                Navigator.of(context).pop();
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            PlantMeasureBatchAction(measureType!)));
              },
            ),
            ExpansionTile(
              leading: Icon(
                MdiIcons.leaf,
                color: c,
                size: iconSize,
              ),
              title: SmashUI.normalText(
                AppLocalizations.of(context)!.materials,
                bold: true,
                color: c,
              ),
              children: [
                ListTile(
                  leading: Icon(
                    MdiIcons.compost,
                    color: c,
                    size: iconSize,
                  ),
                  title: SmashUI.normalText(
                    AppLocalizations.of(context)!.reportPlantDeaths,
                    bold: true,
                    color: c,
                  ),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PlantDeathsBatchAction()));
                  },
                ),
                ListTile(
                  leading: Icon(
                    MdiIcons.leafCircleOutline,
                    size: iconSize,
                    color: c,
                  ),
                  title: SmashUI.normalText(
                    AppLocalizations.of(context)!.copyMaterial,
                    bold: true,
                    color: c,
                  ),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CopyMaterialWidget()));
                  },
                ),
              ],
            ),
            ExpansionTile(
              leading: Icon(
                MdiIcons.tag,
                color: c,
                size: iconSize,
              ),
              title: SmashUI.normalText(
                AppLocalizations.of(context)!.addAndEditLabel,
                bold: true,
                color: c,
              ),
              children: [
                ListTile(
                  leading: Icon(
                    MdiIcons.tagPlus,
                    color: c,
                    size: iconSize,
                  ),
                  title: SmashUI.normalText(
                    AppLocalizations.of(context)!.addLabel,
                    bold: true,
                    color: c,
                  ),
                  onTap: () async {
                    final result = await showDialog<List<dynamic>>(
                      context: context,
                      builder: (context) => ExperimentThesisSelectionDialog(),
                    );
                    if (result == null || result.length != 2) {
                      return;
                    }

                    var experiment = result[0] as Experiment;
                    var thesis = result[1] as Thesis;

                    Navigator.of(context).pop();
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                PlantLabelBatchAction(experiment, thesis)));
                  },
                ),
                ListTile(
                  leading: Icon(
                    MdiIcons.tagText,
                    color: c,
                    size: iconSize,
                  ),
                  title: SmashUI.normalText(
                    AppLocalizations.of(context)!.assignLabelFromFile,
                    bold: true,
                    color: c,
                  ),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => LabelFromFileAction()));
                  },
                ),
                ListTile(
                  leading: Icon(
                    MdiIcons.tagMultiple,
                    color: c,
                    size: iconSize,
                  ),
                  title: SmashUI.normalText(
                    AppLocalizations.of(context)!.moveLabels,
                    bold: true,
                    color: c,
                  ),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await Navigator.push(context,
                        MaterialPageRoute(builder: (context) => MoveLabel()));
                  },
                ),
              ],
            ),
            Container(
              height: 1,
              color: FemColors.grayBackground,
            ),
            ListTile(
              leading: Icon(
                MdiIcons.camera,
                color: c,
                size: iconSize,
              ),
              title: SmashUI.normalText(
                AppLocalizations.of(context)!.takeFieldPicture,
                bold: true,
                color: c,
              ),
              onTap: () async {
                Navigator.of(context).pop();

                var defaultSensor = await GpPreferences()
                    .getString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);
                var sensorDecode = jsonDecode(defaultSensor!);
                if (defaultSensor != null && sensorDecode["id"] != -1) {
                  await takeGeneralPicture(context);
                } else {
                  showLoadSensor(context);
                }
              },
            ),
            Visibility(
                visible: selectionState.plant != null,
                child: Column(children: [
                  ListTile(
                    leading: Icon(
                      MdiIcons.camera,
                      color: c,
                      size: iconSize,
                    ),
                    title: SmashUI.normalText(
                      AppLocalizations.of(context)!.takePlantPicture,
                      bold: true,
                      color: c,
                    ),
                    onTap: () async {
                      Navigator.of(context).pop();

                      var defaultSensor = await GpPreferences().getString(
                          FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);
                      var sensorDecode = jsonDecode(defaultSensor!);
                      if (defaultSensor != null && sensorDecode["id"] != -1) {
                        await takeGeneralPicture(context, selectionState.plant);
                      } else {
                        showLoadSensor(context);
                      }
                    },
                  ),
                ])),
            ListTile(
              leading: Icon(
                MdiIcons.camera,
                color: c,
                size: iconSize,
              ),
              title: SmashUI.normalText(
                AppLocalizations.of(context)!.detectInsect,
                bold: true,
                color: c,
              ),
              onTap: () async {
                Navigator.of(context).pop();

                var defaultSensor = await GpPreferences()
                    .getString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);
                var sensorDecode = jsonDecode(defaultSensor!);
                if (defaultSensor != null && sensorDecode["id"] != -1) {
                  await takeInsectPicture(context);
                } else {
                  showLoadSensor(context);
                }
              },
            ),
            Container(
              height: 1,
              color: FemColors.grayBackground,
            ),
          ])),
      ListTile(
        leading: Icon(
          Icons.settings,
          color: c,
          size: iconSize,
        ),
        title: SmashUI.normalText(
          AppLocalizations.of(context)!.settings,
          bold: true,
          color: c,
        ),
        onTap: () async {
          Navigator.of(context).pop();
          await Navigator.push(context,
              MaterialPageRoute(builder: (context) => const SettingsWidget()));
        },
      ),
      ListTile(
        leading: Icon(
          Icons.cached,
          color: c,
          size: iconSize,
        ),
        title: SmashUI.normalText(
          AppLocalizations.of(context)!.clearCache,
          bold: true,
          color: c,
        ),
        onLongPress: () async {
          // this will propose to clear teh whole cache
          await SmashCache().clear();

          await SmashDialogs.showToast(
              context, AppLocalizations.of(context)!.cacheCompletelyCleared,
              durationSeconds: 3);
        },
        onTap: () async {
          Navigator.of(context).pop();

          String? storeName =
              await DigiAgriCache.clearCacheBySelectionState(context);
          if (storeName != null) {
            await SmashDialogs.showToast(context,
                AppLocalizations.of(context)!.cacheClearedFor(storeName),
                durationSeconds: 3);
          } else {
            await SmashDialogs.showWarningDialog(
              context,
              AppLocalizations.of(context)!.noCacheCleared,
            );
          }
        },
      ),
      ListTile(
        leading: Icon(
          MdiIcons.informationOutline,
          color: c,
          size: iconSize,
        ),
        title: SmashUI.normalText(
          AppLocalizations.of(context)!.about,
          bold: true,
          color: c,
        ),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (context) => const AboutPage())),
      ),
    ];
  }

  static Future<void> takeInsectPicture(BuildContext context) async {
    if (isDesktop()) {
      await SmashDialogs.showWarningDialog(context,
          AppLocalizations.of(context)!.itIsNotPossibleTakeImageFromDesktop);
      return;
    }
    var cameras = await getCameras();
    if (cameras.isEmpty) {
      await SmashDialogs.showErrorDialog(
          context, AppLocalizations.of(context)!.noCameraFound);
      return;
    }

    String resolutionValue = GpPreferences().getStringSync(
            SmashPreferencesKeys.KEY_CAMERA_RESOLUTION,
            CameraResolutions.MEDIUM) ??
        CameraResolutions.MEDIUM;
    int? frameWidth = GpPreferences()
        .getIntSync(SmashPreferencesKeys.KEY_CAMERA_FRAME_W, null);
    int? frameHeight = GpPreferences()
        .getIntSync(SmashPreferencesKeys.KEY_CAMERA_FRAME_H, null);
    String? frameColor = GpPreferences()
        .getStringSync(SmashPreferencesKeys.KEY_CAMERA_FRAME_COLOR, "#00FF00");
    FrameProperties? frameProperties;
    if (frameWidth != null &&
        frameHeight != null &&
        frameWidth > 0 &&
        frameHeight > 0) {
      var ratio = frameWidth / frameHeight;
      frameProperties = FrameProperties.defineRatio(ratio,
          color: ColorExt(frameColor!), strokeWidth: 3);
    }
    if (context.mounted) {
      String? img = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdvancedCameraWidget(
              cameras,
              frameProperties: frameProperties,
              cameraResolution: resolutionValue,
            ),
          ));
      if (context.mounted) {
        if (img != null && img.isNotEmpty && File(img).existsSync()) {
          await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => InsectPhotoUploaderView(img)));
        } else {
          SmashDialogs.showToast(
              context, AppLocalizations.of(context)!.noImageTaken,
              durationSeconds: 3);
        }
      }
    }
  }

  static Future<void> takeGeneralPicture(BuildContext context,
      [FieldPlant? plant]) async {
    if (isDesktop()) {
      await SmashDialogs.showWarningDialog(context,
          AppLocalizations.of(context)!.itIsNotPossibleTakeImageFromDesktop);
      return;
    }
    var cameras = await getCameras();
    if (cameras.isEmpty) {
      await SmashDialogs.showErrorDialog(
          context, AppLocalizations.of(context)!.noCameraFound);
      return;
    }

    String resolutionValue = GpPreferences().getStringSync(
            SmashPreferencesKeys.KEY_CAMERA_RESOLUTION,
            CameraResolutions.MEDIUM) ??
        CameraResolutions.MEDIUM;

    if (context.mounted) {
      String? img = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdvancedCameraWidget(
              cameras,
              cameraResolution: resolutionValue,
            ),
          ));
      if (context.mounted) {
        if (img != null && img.isNotEmpty && File(img).existsSync()) {
          await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      GeneralPhotoUploaderView(img, plant: plant)));
        } else {
          SmashDialogs.showToast(
              context, AppLocalizations.of(context)!.noImageTaken,
              durationSeconds: 3);
        }
      }
    }
  }
}

class InsectPhotoUploaderView extends StatefulWidget {
  final String imagePath;

  const InsectPhotoUploaderView(this.imagePath, {super.key});

  @override
  State<InsectPhotoUploaderView> createState() =>
      InsectPhotoUploaderViewState();
}

class InsectPhotoUploaderViewState extends State<InsectPhotoUploaderView> {
  int uploadState = 0; // 0 = uploading, 1 = done, 2 = error
  String? errorMessage = null;
  String doneMessage = "";

  @override
  void initState() {
    super.initState();

    uploadImage();
  }

  Future<void> uploadImage() async {
    var img = widget.imagePath;
    print("Uploading image: $img");
    var imageBytes = ImageUtilities.bytesFromImageFile(img);
    var ts = TimeUtilities.ISO8601_TS_FORMATTER.format(DateTime.now());
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    var defaultBand = await GpPreferences()
        .getString(FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED, null);
    var band = RemoteBandData().populateFromMap(jsonDecode(defaultBand!));
    var defaultSensor = await GpPreferences()
        .getString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);
    var sensor = RemoteBandData().populateFromMap(jsonDecode(defaultSensor!));

    FemGpsState gpsState = Provider.of<FemGpsState>(context, listen: false);

    var dataMap = {
      'field': selectionState.field!.id,
      'band': band.id,
      'sensor': sensor.id,
      'time': ts,
      'image': base64Encode(imageBytes),
    };
    var lastPosition = gpsState.lastPosition;
    if (lastPosition != null && gpsState.hasFix()) {
      dataMap['geom'] =
          'POINT(${lastPosition.longitude} ${lastPosition.latitude})';
    }
    doneMessage = AppLocalizations.of(context)!.noMessageAvailable;

    try {
      Map<String, dynamic>? errorMap = {};
      var response =
          await femApi!.postPredictInsectsImage(dataMap, error: errorMap);
      if (errorMap.isNotEmpty) {
        errorMessage = errorMap["error"];
        setState(() {
          uploadState = 2;
        });
      } else {
        var detail = response["detail"];
        if (detail != null) {
          doneMessage = detail.toString();
          setState(() {
            uploadState = 1;
          });
        } else {
          doneMessage = AppLocalizations.of(context)!.imageUploadedNoResponse;
          setState(() {
            uploadState = 1;
          });
        }
      }
    } catch (e) {
      errorMessage =
          AppLocalizations.of(context)!.couldNotUploadPictureToServer +
              ":: " +
              e.toString();
      setState(() {
        uploadState = 2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget finalWidget = Container();
    if (uploadState == 0) {
      finalWidget = Center(
        child: Column(
          children: [
            SmashCircularProgress(
              label: AppLocalizations.of(context)!.uploadingImage,
              doBold: true,
              doTitle: true,
            ),
            Image.file(File(widget.imagePath)),
          ],
        ),
      );
    } else if (uploadState == 1) {
      finalWidget = Center(
        child: SmashUI.titleText(doneMessage,
            color: FemColors.mainDecorations, bold: true),
      );
    } else if (uploadState == 2) {
      if (errorMessage == null) {
        errorMessage = AppLocalizations.of(context)!.unknownError;
      }
      finalWidget = Center(
        child: SmashUI.titleText(errorMessage!,
            color: FemColors.mainSelection, bold: true),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.detectInsectImageUpload),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: finalWidget,
      ),
    );
  }
}

class GeneralPhotoUploaderView extends StatefulWidget {
  final String imagePath;
  final FieldPlant? plant;

  const GeneralPhotoUploaderView(this.imagePath,
      {FieldPlant? this.plant, super.key});

  @override
  State<GeneralPhotoUploaderView> createState() =>
      GeneralPhotoUploaderViewState();
}

class GeneralPhotoUploaderViewState extends State<GeneralPhotoUploaderView> {
  int uploadState = 0; // 0 = uploading, 1 = done, 2 = error
  String? errorMessage = null;
  String doneMessage = "No message available";

  @override
  void initState() {
    super.initState();

    uploadImage();
  }

  Future<void> uploadImage() async {
    var img = widget.imagePath;
    var plant = widget.plant;
    print("Uploading image: $img");
    var imageBytes = ImageUtilities.bytesFromImageFile(img);
    var ts = TimeUtilities.ISO8601_TS_FORMATTER.format(DateTime.now());
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    var defaultBand = await GpPreferences()
        .getString(FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED, null);
    var band = RemoteBandData().populateFromMap(jsonDecode(defaultBand!));
    var defaultSensor = await GpPreferences()
        .getString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);
    var sensor = RemoteBandData().populateFromMap(jsonDecode(defaultSensor!));

    FemGpsState gpsState = Provider.of<FemGpsState>(context, listen: false);

    var dataMap = {
      'band_id': band.id,
      'sensor_id': sensor.id,
      'time': ts,
      'image': base64Encode(imageBytes),
    };
    if (plant != null) {
      dataMap['plant_id'] = plant.id!;
    } else {
      dataMap['field_id'] = selectionState.field!.id!;
    }
    var lastPosition = gpsState.lastPosition;
    if (lastPosition != null && gpsState.hasFix() && plant == null) {
      dataMap['geom'] =
          'POINT(${lastPosition.longitude} ${lastPosition.latitude})';
    }

    try {
      Map<String, dynamic>? errorMap = {};
      var response;
      if (plant != null) {
        response = await femApi!.postPlantImage(
            dataMap, selectionState.farm.id, selectionState.field!.id, plant.id,
            error: errorMap);
      } else {
        response = await femApi!.postFieldImage(
            dataMap, selectionState.farm.id, selectionState.field!.id,
            error: errorMap);
      }
      if (errorMap.isNotEmpty) {
        errorMessage = errorMap["error"];
        setState(() {
          uploadState = 2;
        });
      } else {
        var detail = response["detail"];
        if (detail != null) {
          doneMessage = detail.toString();
          setState(() {
            uploadState = 1;
          });
        } else {
          doneMessage = AppLocalizations.of(context)!.imageUploadedNoResponse;
          setState(() {
            uploadState = 1;
          });
        }
      }
    } catch (e) {
      errorMessage =
          AppLocalizations.of(context)!.couldNotUploadPictureToServer +
              ":: " +
              e.toString();
      setState(() {
        uploadState = 2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget finalWidget = Container();
    if (uploadState == 0) {
      finalWidget = Center(
        child: Column(
          children: [
            SmashCircularProgress(
              label: AppLocalizations.of(context)!.uploadingImage,
              doBold: true,
              doTitle: true,
            ),
            Image.file(File(widget.imagePath)),
          ],
        ),
      );
    } else if (uploadState == 1) {
      finalWidget = Center(
        child: SmashUI.titleText(doneMessage,
            color: FemColors.mainDecorations, bold: true),
      );
    } else if (uploadState == 2) {
      if (errorMessage == null) {
        errorMessage = AppLocalizations.of(context)!.unknownError;
      }
      finalWidget = Center(
        child: SmashUI.titleText(errorMessage!,
            color: FemColors.mainSelection, bold: true),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.takeFieldPicture),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: finalWidget,
      ),
    );
  }
}

class FemColors {
  static final ColorExt mainBackground = ColorExt("#f9f9f9");
  static final ColorExt mainBackgroundDarkTheme = ColorExt("#f9f9f9");

  static final ColorExt mainDecorations = ColorExt("#76b72a");
  static final ColorExt mainDecorationsDarkTheme = ColorExt("#679036");
  static const int mainDecorationsR = 46;
  static const int mainDecorationsG = 72;
  static const int mainDecorationsB = 16;

  static final ColorExt titleColor = mainDecorationsDarkTheme;

  static final ColorExt mainDecorationsDarker = ColorExt("#506735");
  static const int mainDecorationsDarkR = 31;
  static const int mainDecorationsDarkG = 40;
  static const int mainDecorationsDarkB = 21;

  static final ColorExt mainTextColor = ColorExt("#42280e");
  static final ColorExt mainTextColorNeutral = ColorExt("#000000");

  static final ColorExt mainSelection = ColorExt("#ff8484");
  static final ColorExt mainSelectionDarkTheme = ColorExt("#42280e");

  static final ColorExt mainSelectionBorder = ColorExt("#42280e");
  static const int mainSelectionBorderR = 135;
  static const int mainSelectionBorderG = 0;
  static const int mainSelectionBorderB = 0;

  static final ColorExt mainDanger = ColorExt("#FF0000");
  static final ColorExt mainDangerDark = ColorExt("#8b0000");
  static final ColorExt mainWarning = ColorExt("#FFFF00");
  static final ColorExt gpsNoPermission = ColorExt("#ff8484");
  static final ColorExt gpsOnNoFix = ColorExt("#ffd293");
  static final ColorExt gpsOnWithFix = ColorExt("#00ff08");
  static final ColorExt gpsLogging = ColorExt("#84beff");
  static final ColorExt gpsOff = ColorExt("#ff8484");
  static final ColorExt snackBarColor = ColorExt("#daffffff");

  static final ColorExt grayBackground =
      ColorExt.fromColor(Color.fromRGBO(105, 105, 105, 0.5));

  static final ColorExt tableBorder = mainDecorations;

  static final MaterialColor mainBackgroundMc = toMaterialColor(mainBackground);
  static final MaterialColor mainDecorationsMc =
      toMaterialColor(mainDecorations);
  static final MaterialColor mainDecorationsMcDarkTheme =
      toMaterialColor(mainDecorationsDarkTheme);
  static final MaterialColor mainDecorationsDarkerMc =
      toMaterialColor(mainDecorationsDarker);
  static final MaterialColor mainTextColorMc = toMaterialColor(mainTextColor);
  static final MaterialColor mainTextColorNeutralMc =
      toMaterialColor(mainTextColorNeutral);
  static final MaterialColor mainSelectionMc = toMaterialColor(mainSelection);
  static final MaterialColor mainSelectionMcDarkTheme =
      toMaterialColor(mainSelectionDarkTheme);
  static final MaterialColor mainSelectionBorderMc =
      toMaterialColor(mainSelectionBorder);
}

/// A tile widget that listens to progress.
///
/// Multiple [Progresstiles]s can be chained together and will be
/// executed one by one, when theprevious process has finished.
class ProgressTile extends StatefulWidget {
  final ValueNotifier orderNotifier;
  final int order;

  final String doneMsg;

  final IconData iconData;

  final String initMsg;
  final Future<String?> Function(BuildContext) processFunction;

  const ProgressTile(this.iconData, this.initMsg, this.doneMsg,
      this.orderNotifier, this.order, this.processFunction,
      {Key? key})
      : super(key: key);

  @override
  ProgressTileState createState() => ProgressTileState();
}

class ProgressTileState extends State<ProgressTile> {
  bool isDone = false;
  bool isStarted = false;
  String? error;
  VoidCallback? _orderListener;

  @override
  void initState() {
    if (widget.orderNotifier.value == widget.order) {
      process();
    } else {
      _orderListener = () {
        if (!mounted) return;
        if (widget.orderNotifier.value == widget.order) {
          process();
        }
      };
      widget.orderNotifier.addListener(_orderListener!);
    }
    super.initState();
  }

  process() async {
    if (!mounted) return;
    setState(() {
      isStarted = true;
    });
    error = await widget.processFunction(context);
    if (error == null) {
      widget.orderNotifier.value = widget.orderNotifier.value + 1;
    }
    isDone = true;
    isStarted = false;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    if (_orderListener != null) {
      try {
        widget.orderNotifier.removeListener(_orderListener!);
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    TextStyle? textStyle;
    if (isStarted) {
      textStyle = TextStyle(
        color: FemColors.mainSelection,
        fontWeight: FontWeight.bold,
      );
    }
    var color = isStarted ? FemColors.mainSelection : null;
    return ListTile(
      leading: Icon(
        widget.iconData,
        color: color,
      ),
      title: error == null
          ? Text(
              isDone ? widget.doneMsg : widget.initMsg,
              style: textStyle,
            )
          : TextButton(
              child: Text(
                AppLocalizations.of(context)!.anErrorOccurred,
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              onPressed: () async {
                await SmashDialogs.showErrorDialog(context, error!);
              },
            ),
    );
  }
}

/// Show a warning dialog, adding an optional [title] and a [prompt] for the user.
Future<void> showWarningDialogPage(BuildContext context, String prompt,
    {String title = "Warning", var page}) async {
  await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            textAlign: TextAlign.center,
          ),
          content: Wrap(
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.all(15.0),
                child: Icon(
                  Icons.warning,
                  color: Colors.orange,
                  size: SIMPLE_DIALOGS_ICONSIZE,
                ),
              ),
              Text(prompt),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (page == null) {
                  Navigator.pop(context);
                } else {
                  Navigator.pop(context);
                  Navigator.push(
                      context, MaterialPageRoute(builder: (context) => page));
                }
              },
              child: Text(AppLocalizations.of(context)!.ok),
            )
          ],
        );
      });
}

Future<void> showLoadSensor(
  BuildContext context,
) async {
  FemProjectState projectState =
      Provider.of<FemProjectState>(context, listen: false);
  var doAddAsSensor = await SmashDialogs.showConfirmDialog(
      context,
      AppLocalizations.of(context)!.addDeviceSensor,
      AppLocalizations.of(context)!.doYouWantLoadImages);
  if (doAddAsSensor != null && doAddAsSensor) {
    var deviceInfo = Device();
    var uid = await deviceInfo.getDeviceId();
    var model = await deviceInfo.getModel();
    var name = await deviceInfo.getName();
    var data = {"name": model, "description": name, "uid": uid, "url": null};
    var femApi = projectState.getFemApi();
    Map<String, dynamic> error = {};
    var response = await femApi!.postSensorNoFarm(data, error: error);
    if (error.isNotEmpty) {
      error = {};
      List<RemoteSensor> sensorsList =
          await femApi.getSensorNoFarm(error: error);
      if (error.isNotEmpty) {
        await SmashDialogs.showErrorDialog(context, error["error"]);
      } else {
        RemoteSensor remoteSensor = sensorsList
            .firstWhere((element) => element.uid != null && element.uid == uid);
        await GpPreferences().setString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED,
            remoteSensor.toJsonString());
      }
    } else {
      RemoteSensor remoteSensor = RemoteSensor().populateFromMap(response);
      await GpPreferences().setString(
          FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, remoteSensor.toJsonString());
    }
  } else {
    var dummyRemoteSensor = RemoteSensor()..id = -1;
    await GpPreferences().setString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED,
        dummyRemoteSensor.toJsonString());
  }
}

/// Extension to be able to properly format the urls.
extension StringFormating on String {
  String format(List<String> values) {
    int index = 0;
    return replaceAllMapped(RegExp(r'{.*?}'), (_) {
      final value = values[index];
      index++;
      return value;
    });
  }

  String formatWithMap(Map<String, String> mappedValues) {
    return replaceAllMapped(RegExp(r'{(.*?)}'), (match) {
      final mapped = mappedValues[match[1]];
      if (mapped == null) {
        throw ArgumentError(
            '$mappedValues does not contain the key "${match[1]}"');
      }
      return mapped;
    });
  }
}

bool isDesktop() {
  return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
}

List<String> checkUrl(base) {
  var splitBase = base.split("/");
  if (splitBase.length == 1) {
    return [splitBase[0], ""];
  } else {
    return [splitBase[0], splitBase.sublist(1).join("/")];
  }
}

// Function to return a correct https URL
Uri urlHttps(base, url, parameters) {
  // TODO with dart 3.0 it is possible to get two different variables
  var subdomain = checkUrl(base);
  var newurl = [subdomain[1], url].join("/");
  if (parameters != null) {
    return Uri.https(subdomain[0]!, newurl, parameters);
  } else {
    return Uri.https(subdomain[0]!, newurl);
  }
}

// Function to return a correct http URL
Uri urlHttp(base, url, parameters) {
  // TODO with dart 3.0 it is possible to get two different variables
  var subdomain = checkUrl(base);
  var newurl = [subdomain[1], url].join("/");
  if (parameters != null) {
    return Uri.http(subdomain[0]!, newurl, parameters);
  } else {
    return Uri.http(subdomain[0]!, newurl);
  }
}

class ExtendableList<E> extends ListBase<E> {
  final List<E> l = [];
  ExtendableList();

  void set length(int newLength) {
    l.length = newLength;
  }

  int get length => l.length;
  E operator [](int index) => l[index];
  void operator []=(int index, E value) {
    l[index] = value;
  }
}

/// A converter class that, given a [SmashFormItem], checks if the item has a specific key and value,
/// and if so, changes the type of the item to a new type and optionally sets new values.
/// Setting the values part can be necessary for example when changin from an integer form to
/// a combo form, in which case possible values need to be set.
class FormItemTypeConverter {
  final String checkKey;
  final dynamic checkValue;
  final String changeKey;
  final dynamic values;
  final String newType;
  FormItemTypeConverter(this.checkKey, this.checkValue, this.changeKey,
      this.values, this.newType);

  void applyTo(SmashSection section) {
    SmashFormItem? checkFormItem = null;
    SmashFormItem? changeFormItem = null;

    var forms = section.getForms();
    for (var form in forms) {
      var formItems = form.getFormItems();
      for (var formItem in formItems) {
        var map = formItem.map;
        if (map.containsKey(TAG_KEY)) {
          String objKey = map[TAG_KEY].trim();
          if (objKey == checkKey) {
            if (map[TAG_VALUE] == checkValue) {
              checkFormItem = formItem;
            }
          }
          if (objKey == changeKey) {
            changeFormItem = formItem;
          }
        }
      }
    }
    if (checkFormItem == null || changeFormItem == null) {
      return;
    }

    var changeMap = changeFormItem.map;
    changeMap[TAG_TYPE] = newType;
    changeFormItem.type = newType;
    if (values != null) {
      changeMap[TAG_VALUES] = values;
    }
  }
}

// extend String with new methods
extension StringCasingExtension on String {
  String toCapitalized() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';
  String toTitleCase() => replaceAll(RegExp(' +'), ' ')
      .split(' ')
      .map((str) => str.toCapitalized())
      .join(' ');
}

//function to check if a point is in a polygon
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

class FormUrlItemsSetterHelper {
  static final String farmName = "farm";
  static final String fieldName = "field";
  static final String subfieldName = "subfield";
  static final String rowName = "row";
  static final String plantName = "plant";
  static final String experimentName = "experiment";

  static void setFarm(BuildContext context, dynamic farmId) {
    setFormUrlItem(context, farmName, farmId);
  }

  static void setFarmSilently(BuildContext context, dynamic farmId) {
    setFormUrlItemSilently(context, farmName, farmId);
  }

  static void removeFarm(BuildContext context) {
    removeFormUrlItem(context, farmName);
  }

  static void removeFarmSilently(BuildContext context) {
    removeFormUrlItemSilently(context, farmName);
  }

  static void setField(BuildContext context, dynamic fieldId) {
    setFormUrlItem(context, fieldName, fieldId);
  }

  static void setFieldSilently(BuildContext context, dynamic fieldId) {
    setFormUrlItemSilently(context, fieldName, fieldId);
  }

  static void removeField(BuildContext context) {
    removeFormUrlItem(context, fieldName);
  }

  static void removeFieldSilently(BuildContext context) {
    removeFormUrlItemSilently(context, fieldName);
  }

  static void setSubField(BuildContext context, dynamic subFieldId) {
    setFormUrlItem(context, subfieldName, subFieldId);
  }

  static void setSubFieldSilently(BuildContext context, dynamic subFieldId) {
    setFormUrlItemSilently(context, subfieldName, subFieldId);
  }

  static void removeSubField(BuildContext context) {
    removeFormUrlItem(context, subfieldName);
  }

  static void removeSubFieldSilently(BuildContext context) {
    removeFormUrlItemSilently(context, subfieldName);
  }

  static void setRow(BuildContext context, dynamic rowId) {
    setFormUrlItem(context, rowName, rowId);
  }

  static void setRowSilently(BuildContext context, dynamic rowId) {
    setFormUrlItemSilently(context, rowName, rowId);
  }

  static void removeRow(BuildContext context) {
    removeFormUrlItem(context, rowName);
  }

  static void removeRowSilently(BuildContext context) {
    removeFormUrlItemSilently(context, rowName);
  }

  static void setPlant(BuildContext context, dynamic plantId) {
    setFormUrlItem(context, plantName, plantId);
  }

  static void setPlantSilently(BuildContext context, dynamic plantId) {
    setFormUrlItemSilently(context, plantName, plantId);
  }

  static void removePlant(BuildContext context) {
    removeFormUrlItem(context, plantName);
  }

  static void removePlantSilently(BuildContext context) {
    removeFormUrlItemSilently(context, plantName);
  }

  static void setExperiment(BuildContext context, dynamic experimentId) {
    setFormUrlItem(context, experimentName, experimentId);
  }

  static void setExperimentSilently(
      BuildContext context, dynamic experimentId) {
    setFormUrlItemSilently(context, experimentName, experimentId);
  }

  static void removeExperiment(BuildContext context) {
    removeFormUrlItem(context, experimentName);
  }

  static void removeExperimentSilently(BuildContext context) {
    removeFormUrlItemSilently(context, experimentName);
  }

  static void reset(BuildContext context) {
    FormUrlItemsState formUrlItemsState =
        Provider.of<FormUrlItemsState>(context, listen: false);
    formUrlItemsState.resetFormUrlItems();
  }

  static void removeFormUrlItemSilently(
      BuildContext context, String variableName) {
    FormUrlItemsState formUrlItemsState =
        Provider.of<FormUrlItemsState>(context, listen: false);

    // the hierarchy is farm, field, subfield, row, plant. If one above is removed, also
    // the ones below should be removed.
    if (variableName == farmName) {
      formUrlItemsState.removeFormUrlItemSilently(fieldName);
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
      formUrlItemsState.removeFormUrlItemSilently(experimentName);
    } else if (variableName == fieldName) {
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == subfieldName) {
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == rowName) {
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    }

    formUrlItemsState.removeFormUrlItemSilently(variableName);
  }

  static void removeFormUrlItem(BuildContext context, String variableName) {
    FormUrlItemsState formUrlItemsState =
        Provider.of<FormUrlItemsState>(context, listen: false);
    // the hierarchy is farm, field, subfield, row, plant. If one above is removed, also
    // the ones below should be removed.
    if (variableName == farmName) {
      formUrlItemsState.removeFormUrlItemSilently(fieldName);
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
      formUrlItemsState.removeFormUrlItemSilently(experimentName);
    } else if (variableName == fieldName) {
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == subfieldName) {
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == rowName) {
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    }
    formUrlItemsState.removeFormUrlItem(variableName);
  }

  static void setFormUrlItemSilently(
      BuildContext context, String variableName, dynamic value) {
    FormUrlItemsState formUrlItemsState =
        Provider.of<FormUrlItemsState>(context, listen: false);

    // the hierarchy is farm, field, subfield, row, plant. If one above is set,
    // the ones below should be removed.
    if (variableName == farmName) {
      formUrlItemsState.removeFormUrlItemSilently(fieldName);
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
      formUrlItemsState.removeFormUrlItemSilently(experimentName);
    } else if (variableName == fieldName) {
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == subfieldName) {
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == rowName) {
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    }

    formUrlItemsState.setFormUrlItemSilently(variableName, value);
  }

  static void setFormUrlItem(
      BuildContext context, String variableName, dynamic value) {
    FormUrlItemsState formUrlItemsState =
        Provider.of<FormUrlItemsState>(context, listen: false);
    // the hierarchy is farm, field, subfield, row, plant. If one above is set,
    // the ones below should be removed.
    if (variableName == farmName) {
      formUrlItemsState.removeFormUrlItemSilently(fieldName);
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
      formUrlItemsState.removeFormUrlItemSilently(experimentName);
    } else if (variableName == fieldName) {
      formUrlItemsState.removeFormUrlItemSilently(subfieldName);
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == subfieldName) {
      formUrlItemsState.removeFormUrlItemSilently(rowName);
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    } else if (variableName == rowName) {
      formUrlItemsState.removeFormUrlItemSilently(plantName);
    }

    formUrlItemsState.setFormUrlItem(variableName, value);
  }
}

Future<void> checkVersions(BuildContext context, String serverVersion) async {
  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  String version = packageInfo.version;
  var localVersionList =
      version.replaceAll("v", "").split('.').map((e) => int.parse(e)).toList();
  var serverVersionList = serverVersion
      .replaceAll("v", "")
      .split('.')
      .map((e) => int.parse(e))
      .toList();
  if (localVersionList[0] != serverVersionList[0]) {
    // major version difference
    await SmashDialogs.showWarningDialog(
      context,
      AppLocalizations.of(context)!.majorVersionMismatchWarning(
          serverVersion.replaceAll("v", ""), version),
      title: AppLocalizations.of(context)!.versionMismatch,
    );
  } else if (localVersionList[1] != serverVersionList[1]) {
    // minor version difference
    await SmashDialogs.showWarningDialog(
      context,
      AppLocalizations.of(context)!.minorVersionMismatchWarning(
          serverVersion.replaceAll("v", ""), version),
      title: AppLocalizations.of(context)!.versionMismatch,
    );
  }
}
