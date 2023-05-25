// ignore_for_file: constant_identifier_names

import 'dart:io';

import 'package:digiagriapp/org/digiagriapp/api/api_connection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:device_info_plus/device_info_plus.dart';

const APP_NAME = "DigiAgriApp";

class FemMaps {
  static final KEY_BACKGROUND_MAP = "FEM_KEY_BACKGROUND_MAP";
  static var BACKGROUND_MAPS = {
    "OpenStreetMap": TileLayerOptions(
        urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
        subdomains: ['a', 'b', 'c']),
    "Sentinel cloudfree": TileLayerOptions(
        wmsOptions: WMSTileLayerOptions(
          baseUrl: 'https://{s}.s2maps-tiles.eu/wms/?',
          layers: ['s2cloudless-2020_3857'],
        ),
        subdomains: const ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'])
  };
  static var DEFAULT_BACKGROUND_MAP =
      BACKGROUND_MAPS[FemApi.DEFAULT_BACKGROUND_MAP_NAME];

  static TileLayerOptions getMap(String name) {
    var map = BACKGROUND_MAPS[name] ?? DEFAULT_BACKGROUND_MAP;
    return map!;
  }

  static Future<TileLayerOptions> getMapFromPreferences() async {
    String? name = await GpPreferences().getString(
        FemMaps.KEY_BACKGROUND_MAP, FemDefaultConfig.mapsBackgroundName);
    if (name == null) {
      return DEFAULT_BACKGROUND_MAP!;
    }
    var map = BACKGROUND_MAPS[name] ?? DEFAULT_BACKGROUND_MAP;
    return map!;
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
  static bool allCharts = true;
  static bool expandCollapsable = false;
  static const mapsBackgroundName = "OpenStreetMap";
  static const chartDays = 7;
}

class FemUI {
  static const double IMAGES_WIDTH_PERC = 5.0;
  static const double MAX_DETAILPAGE_PANELS_HEIGHT = 600;

  static const Map FEM_ICONS = {
    "Fields list": MdiIcons.landFields,
    "Map View": MdiIcons.mapLegend,
    "Sampling": MdiIcons.binoculars,
    "Machinery": MdiIcons.tractorVariant,
    "Info": MdiIcons.informationVariant,
    "Charts": MdiIcons.chartBarStacked,
    "Rows": MdiIcons.landRowsHorizontal,
    "Cultivars": MdiIcons.sprout,
    "Irrigations": MdiIcons.waterPump,
    "Plants": MdiIcons.tree,
  };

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

  static Widget getBottomBarText(title) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        title,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            color: FemColors.mainBackground,
            fontWeight: FontWeight.bold,
            fontSize: 24),
      ),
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

  static Text getListTileText(title) {
    return Text(
      title,
      textAlign: TextAlign.start,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
          color: FemColors.titleColor,
          fontWeight: FontWeight.normal,
          fontSize: 24),
    );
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

  @override
  void initState() {
    if (widget.orderNotifier.value == widget.order) {
      process();
    } else {
      widget.orderNotifier.addListener(() {
        if (widget.orderNotifier.value == widget.order) {
          process();
        }
      });
    }
    super.initState();
  }

  process() async {
    setState(() {
      isStarted = true;
    });
    error = await widget.processFunction(context);
    if (error == null) {
      // we can move on
      widget.orderNotifier.value = widget.orderNotifier.value + 1;
    }
    setState(() {
      isDone = true;
      isStarted = false;
    });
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
              child: const Text(
                "An error occurred",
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
              child: const Text('Ok'),
            )
          ],
        );
      });
}

/// Extension to ba able to properly format the urls.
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

// Function to return a correct https URL
Uri urlHttps(base, url, parameters) {
  if (parameters != null) {
    return Uri.https(base!, url, parameters);
  } else {
    return Uri.https(base!, url);
  }
}

// Function to return a correct http URL
Uri urlHttp(base, url, parameters) {
  if (parameters != null) {
    return Uri.http(base!, url, parameters);
  } else {
    return Uri.http(base!, url);
  }
}

class DAAFormHelper extends AFormhelper {
  late Map<String, dynamic> sectionMap;

  TestFormHelper(String formJson) {
    TagsManager().reset();
    TagsManager().readTags(tagsString: formJson);
    var allSectionsMap = TagsManager().getSectionsMap();
    sectionMap = allSectionsMap.values.first;
  }

  @override
  Widget getFormTitleWidget() {
    return SmashUI.titleText("DAA form");
  }

  @override
  int getId() {
    return 1;
  }

  @override
  getPosition() {
    return null;
  }

  @override
  Map<String, dynamic> getSectionMap() {
    return sectionMap;
  }

  @override
  String getSectionName() {
    return sectionMap['sectionname'];
  }

  @override
  Future<List<Widget>> getThumbnailsFromDb(BuildContext context,
      Map<String, dynamic> itemsMap, List<String> imageSplit) {
    // TODO: implement getThumbnailsFromDb
    throw UnimplementedError();
  }

  @override
  bool hasForm() {
    return true;
  }

  @override
  Future<bool> init() async {
    return Future.value(true);
  }

  @override
  Future<void> onSaveFunction(BuildContext context) async {}

  @override
  Future<String?> takePictureForForms(
      BuildContext context, bool fromGallery, List<String> imageSplit) {
    // TODO: implement takePictureForForms
    throw UnimplementedError();
  }

  @override
  Future<String?> takeSketchForForms(
      BuildContext context, List<String> imageSplit) {
    // TODO: implement takeSketchForForms
    throw UnimplementedError();
  }

  @override
  void setData(Map<String, dynamic> newValues) {
    var formNames = TagsManager.getFormNames4Section(sectionMap);
    for (var formName in formNames) {
      var form = TagsManager.getForm4Name(formName, sectionMap);
      if (form != null) {
        var formItems = TagsManager.getFormItems(form);
        FormUtilities.updateFromMap(formItems, newValues);
      }
    }
  }
}
