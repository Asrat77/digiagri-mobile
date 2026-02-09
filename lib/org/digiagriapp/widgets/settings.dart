/*
 * Copyright (c) 2019-2020. Antonello Andrea (www.hydrologis.com). All rights reserved.
 * Use of this source code is governed by a GPL3 license that can be
 * found in the LICENSE file.
 */
import 'dart:convert';

import 'package:DigiAgriApp/main.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:after_layout/after_layout.dart';
import 'package:dart_hydrologis_utils/dart_hydrologis_utils.dart'
    hide TextStyle;
import 'package:flutter/material.dart' hide Form;
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// The settings page containing a list of settings groups that
/// can lead to the group settings pages.
class SettingsWidget extends StatefulWidget {
  const SettingsWidget({Key? key}) : super(key: key);

  @override
  SettingsWidgetState createState() => SettingsWidgetState();
}

class SettingsWidgetState extends State<SettingsWidget> {
  late Widget _selectedSetting;

  @override
  Widget build(BuildContext context) {
    final ListTile deviceSettingTile = ListTile(
        leading: Icon(
          ServerSettingsState.iconData,
          color: FemColors.mainDecorations,
        ),
        title: SmashUI.normalText(AppLocalizations.of(context)!.serverSettings),
        subtitle:
            Text(AppLocalizations.of(context)!.serverConfigurationAndLogIn),
        trailing: const Icon(Icons.arrow_right),
        onTap: () {
          _selectedSetting = const ServerSettings();
          showSettingsSheet(context);
        });

    final ListTile viewSettingTile = ListTile(
        leading: Icon(
          VisualizationSettingsState.iconData,
          color: FemColors.mainDecorations,
        ),
        title: SmashUI.normalText(
            AppLocalizations.of(context)!.visualizationSettings),
        subtitle: Text(AppLocalizations.of(context)!.appVisualizationSettings),
        trailing: const Icon(Icons.arrow_right),
        onTap: () {
          _selectedSetting = const VisualizationSettings();
          showSettingsSheet(context);
        });

    final ListTile cameraSettingTile = ListTile(
        leading: Icon(
          CameraSetting.iconData,
          color: FemColors.mainDecorations,
        ),
        title: SmashUI.normalText(AppLocalizations.of(context)!.cameraSettings),
        subtitle: Text(AppLocalizations.of(context)!.configureCameraSettings),
        trailing: const Icon(Icons.arrow_right),
        onTap: () {
          _selectedSetting = CameraSetting();
          showSettingsSheet(context);
        });

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settings),
        leadingWidth: 100,
        leading: Builder(
          builder: (BuildContext context) {
            return Row(
              children: [
                IconButton(
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FemHomePage(
                            title: APP_NAME,
                          ),
                        ));
                  },
                  icon: const Icon(Icons.home),
                  tooltip: AppLocalizations.of(context)!.goHome,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  tooltip: AppLocalizations.of(context)!.goBack,
                ),
              ],
            );
          },
        ),
      ),
      body: ListView(children: <Widget>[
        deviceSettingTile,
        viewSettingTile,
        cameraSettingTile,
      ]),
    );
  }

  Future showSettingsSheet(BuildContext context) async {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => _selectedSetting));
  }
}

/// The settings page for the server.
///
/// This page allows to enter user and password and login to the server
/// to retireve the token.
class ServerSettings extends StatefulWidget {
  const ServerSettings({Key? key}) : super(key: key);

  @override
  ServerSettingsState createState() {
    return ServerSettingsState();
  }
}

class ServerSettingsState extends State<ServerSettings> with AfterLayoutMixin {
  static var iconData = MdiIcons.cloudLock;
  bool isLoggingIn = false;
  var femApi;

  String? _serverUrl;
  String? _serverUser;
  String? _serverPwd;
  String? serverError;

  @override
  void afterFirstLayout(BuildContext context) {
    getData();
  }

  Future<void> getData() async {
    String? serverUrl = await GpPreferences()
        .getString(FemApi.FEMAPI_KEY_BASEURL, FemDefaultConfig.url);
    String? serverUser = await GpPreferences()
        .getString(FemApi.FEMAPI_KEY_USERNAME, FemDefaultConfig.userName);
    String? serverPwd = await GpPreferences()
        .getString(FemApi.FEMAPI_KEY_PASSWORD, FemDefaultConfig.password);

    // set it in case it was null
    if (serverUrl != null) {
      await GpPreferences().setString(FemApi.FEMAPI_KEY_BASEURL, serverUrl);
    }
    if (serverUser != null) {
      await GpPreferences().setString(FemApi.FEMAPI_KEY_USERNAME, serverUser);
    }
    if (serverPwd != null) {
      await GpPreferences().setString(FemApi.FEMAPI_KEY_PASSWORD, serverPwd);
    }
    setState(() {
      _serverUrl = serverUrl;
      _serverUser = serverUser;
      _serverPwd = serverPwd;
    });
  }

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);

    var p = SmashUI.DEFAULT_PADDING;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Icon(
                iconData,
                color: FemColors.mainBackground,
              ),
            ),
            Text(AppLocalizations.of(context)!.digiAgriAppServerLogin),
          ],
        ),
        leadingWidth: 100,
        leading: Builder(
          builder: (BuildContext context) {
            return Row(
              children: [
                IconButton(
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FemHomePage(
                            title: APP_NAME,
                          ),
                        ));
                  },
                  icon: const Icon(Icons.home),
                  tooltip: AppLocalizations.of(context)!.goHome,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  tooltip: AppLocalizations.of(context)!.goBack,
                ),
              ],
            );
          },
        ),
      ),
      body: _serverUrl == null
          ? Center(
              child: SmashCircularProgress(),
            )
          : SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      margin: SmashUI.defaultMargin(),
                      color: FemColors.mainBackground,
                      child: Column(
                        children: <Widget>[
                          Padding(
                            padding: SmashUI.defaultPadding(),
                            child: SmashUI.normalText(
                                AppLocalizations.of(context)!.serverUrl,
                                bold: true),
                          ),
                          Padding(
                              padding: EdgeInsets.only(
                                  top: p, bottom: p, right: p, left: 2 * p),
                              child: EditableTextField(
                                "server url",
                                _serverUrl!,
                                (res) async {
                                  if (res == null || res.trim().length == 0) {
                                    res = _serverUrl;
                                  }
                                  await GpPreferences().setString(
                                      FemApi.FEMAPI_KEY_BASEURL, res!);
                                  setState(() {
                                    _serverUrl = res;
                                  });
                                },
                                validationFunction: (text) {
                                  if (text!.startsWith("http://") ||
                                      text.startsWith("https://")) {
                                    return null;
                                  } else {
                                    return AppLocalizations.of(context)!
                                        .serverUrlError;
                                  }
                                },
                              )),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      margin: SmashUI.defaultMargin(),
                      color: FemColors.mainBackground,
                      child: Column(
                        children: <Widget>[
                          Padding(
                            padding: SmashUI.defaultPadding(),
                            child: SmashUI.normalText(
                                AppLocalizations.of(context)!.serverUsername,
                                bold: true),
                          ),
                          Padding(
                              padding: EdgeInsets.only(
                                  top: p, bottom: p, right: p, left: 2 * p),
                              child: EditableTextField(
                                "server username",
                                _serverUser!,
                                (res) async {
                                  if (res == null || res.trim().length == 0) {
                                    res = _serverUser;
                                  }
                                  await GpPreferences().setString(
                                      FemApi.FEMAPI_KEY_USERNAME, res!);
                                  setState(() {
                                    _serverUser = res;
                                  });
                                },
                                validationFunction: (text) {
                                  if (text.toString().trim().isNotEmpty) {
                                    return null;
                                  } else {
                                    return AppLocalizations.of(context)!
                                        .enterValidUsername;
                                  }
                                },
                              )),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      margin: SmashUI.defaultMargin(),
                      color: FemColors.mainBackground,
                      child: Column(
                        children: <Widget>[
                          Padding(
                            padding: SmashUI.defaultPadding(),
                            child: SmashUI.normalText(
                                AppLocalizations.of(context)!.serverPassword,
                                bold: true),
                          ),
                          Padding(
                              padding: EdgeInsets.only(
                                  top: p, bottom: p, right: p, left: 2 * p),
                              child: EditableTextField(
                                "server password",
                                _serverPwd!,
                                (res) async {
                                  if (res == null || res.trim().length == 0) {
                                    res = _serverPwd;
                                  }
                                  await GpPreferences().setString(
                                      FemApi.FEMAPI_KEY_PASSWORD, res!);
                                  setState(() {
                                    _serverPwd = res;
                                  });
                                },
                                validationFunction: (text) {
                                  if (text.toString().trim().isNotEmpty) {
                                    return null;
                                  } else {
                                    return AppLocalizations.of(context)!
                                        .enterValidPassword;
                                  }
                                },
                                isPassword: true,
                              )),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: isLoggingIn
                          ? SmashCircularProgress()
                          : OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: FemColors.mainDecorations, width: 3),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(16),
                                  ),
                                ),
                              ),
                              onPressed: () async {
                                try {
                                  setState(() {
                                    isLoggingIn = true;
                                  });
                                  serverError = null;
                                  var errorMsg =
                                      await projectState.login(context);
                                  if (errorMsg != null) {
                                    serverError = errorMsg;
                                  }

                                  if (serverError == null) {
                                    var serverVersion = await projectState
                                        .getFemApi()!
                                        .getServerVersion();
                                    if (serverVersion != null) {
                                      checkVersions(context, serverVersion);
                                    }
                                    var defaultSensor = await GpPreferences()
                                        .getString(
                                            FemApi
                                                .FEMAPI_KEY_REMOTESENSOR_SELECTED,
                                            null);
                                    if (defaultSensor == null) {
                                      showLoadSensor(context);
                                    }
                                    if (mounted) {
                                      Navigator.of(context).pop();
                                    }
                                  }
                                  GenericReloader reloader =
                                      Provider.of<GenericReloader>(context,
                                          listen: false);
                                  reloader.reload();
                                  setState(() {
                                    isLoggingIn = false;
                                  });
                                } catch (e) {
                                  if (mounted) {
                                    setState(() {
                                      isLoggingIn = false;
                                      if (e is StateError) {
                                        serverError = e.message;
                                      }
                                    });
                                  }
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: SmashUI.titleText(
                                    AppLocalizations.of(context)!.logIn),
                              ),
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Center(
                      child: serverError != null
                          ? SmashUI.errorWidget(serverError!,
                              bold: true, color: FemColors.mainDanger)
                          : projectState.getToken() == null
                              ? SmashUI.titleText(
                                  AppLocalizations.of(context)!
                                      .notConnectedLogIn,
                                  bold: true,
                                  color: FemColors.mainDanger)
                              : SmashUI.titleText(
                                  "${AppLocalizations.of(context)!.lastValidConnectionAt} ${TimeUtilities.ISO8601_TS_FORMATTER.format(DateTime.now())}"),
                    ),
                  ),
                  Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Visibility(
                          visible: _serverUrl != null,
                          child: Column(children: [
                            InkWell(
                                onTap: () async {
                                  String url = _serverUrl!;
                                  if (!url.endsWith('/')) {
                                    url += '/';
                                  }
                                  String touUrl =
                                      url + 'website/password_reset/';
                                  await launchUrlString(touUrl);
                                  await GpPreferences().setString(
                                      FemApi.FEMAPI_KEY_PASSWORD,
                                      FemDefaultConfig.password);
                                  await GpPreferences()
                                      .setString(FemApi.FEMAPI_KEY_TOKEN, "");
                                  setState(() {
                                    _serverPwd = "";
                                  });
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.resetPassword,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ))
                          ])))
                ],
              ),
            ),
    );
  }
}

/// The settings page for the visualization.
///
/// This page allows to set some visualization settings.
class VisualizationSettings extends StatefulWidget {
  const VisualizationSettings({Key? key}) : super(key: key);

  @override
  VisualizationSettingsState createState() {
    return VisualizationSettingsState();
  }
}

class VisualizationSettingsState extends State<VisualizationSettings>
    with AfterLayoutMixin {
  static var iconData = MdiIcons.viewDashboard;

  bool? _allPlants = false;
  bool? _allRows = false;
  bool? _subfieldPlants = true;
  bool? _allCharts = true;
  bool? _expandCollapsed = false;
  int? _chartDays = 7;
  bool? _allInfo = true;
  bool? _mapRotation = false;
  String? _firstWindow = "list";
  String? _rowFilter = "multi";
  String? _mapsBackgroundName = "OpenStreetMap";
  Widget? backgroundMapWidget;
  Widget? chartDaysWidget;
  late bool _isLandscape;

  var femApi;
  int? chartDays;
  TextEditingController _controller = TextEditingController();
  String mapName = "";
  String mapUrl = "";
  String mapLayers = "";
  String mapSubdomains = "";
  String mapEpsg = "3857";
  String mapFormat = "";
  String mapVersion = "";
  bool isTms = false;
  Locale _selectedLanguage = Locale("en");
  late LocaleNotifier localeNotifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);
    });
  }

  @override
  void afterFirstLayout(BuildContext context) {
    chartDays = GpPreferences()
        .getIntSync(FemApi.CHART_DAYS_NUMBER, FemDefaultConfig.chartDays);
    getData(context);
  }

  Future<void> getData(BuildContext context) async {
    bool? allPlants = await GpPreferences()
        .getBoolean(FemApi.APP_ALL_PLANTS, FemDefaultConfig.allPlants);
    bool? allRows = await GpPreferences()
        .getBoolean(FemApi.APP_ALL_ROWS, FemDefaultConfig.allPlants);
    bool? subfieldPlants = await GpPreferences().getBoolean(
        FemApi.APP_SUBFIELD_PLANTS, FemDefaultConfig.subfieldPlants);
    bool? allCharts = await GpPreferences()
        .getBoolean(FemApi.APP_ALL_CHARTS, FemDefaultConfig.allCharts);
    bool? expandCollapse = await GpPreferences().getBoolean(
        FemApi.APP_EXPAND_COLLAPSABLE, FemDefaultConfig.expandCollapsable);
    String? mapsBackgroundName = await GpPreferences().getString(
        FemMaps.KEY_BACKGROUND_MAP, FemApi.DEFAULT_BACKGROUND_MAP_NAME);
    String? firstWindow = await GpPreferences()
        .getString(FemApi.APP_FIRST_WINDOW, FemDefaultConfig.firstWindow);
    String? rowFilter = await GpPreferences()
        .getString(FemApi.APP_ROW_FILTER, FemDefaultConfig.rowFilter);
    bool? mapRotation = await GpPreferences()
        .getBoolean(FemApi.MAP_ROTATION, FemDefaultConfig.mapRotation);
    bool? allInfo = await GpPreferences()
        .getBoolean(FemApi.APP_ALL_INFO, FemDefaultConfig.allInfo);

    // set it in case it was null
    if (expandCollapse != null) {
      await GpPreferences()
          .setBoolean(FemApi.APP_EXPAND_COLLAPSABLE, expandCollapse);
    }
    var stringLang = await GpPreferences().getString(FemApi.USER_LANG, "en");
    Locale selLocale = Locale(stringLang!);

    setState(() {
      _allPlants = allPlants;
      _allRows = allRows;
      _subfieldPlants = subfieldPlants;
      _allCharts = allCharts;
      _allInfo = allInfo;
      _expandCollapsed = expandCollapse;
      _mapsBackgroundName = mapsBackgroundName;
      _mapRotation = mapRotation;
      _chartDays = chartDays;
      _controller.text = chartDays.toString();
      _selectedLanguage = selLocale;
      _firstWindow = firstWindow;
      _rowFilter = rowFilter;
      localeNotifier.setLocale(_selectedLanguage);
    });
  }

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);

    _isLandscape = !ScreenUtilities.isPortrait(context);

    femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }
    backgroundMapWidget = SizedBox(
      width: double.infinity,
      child: Card(
        margin: SmashUI.defaultMargin(),
        color: FemColors.mainBackground,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Row(
              children: [
                Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: SmashUI.normalText(
                        AppLocalizations.of(context)!.chooseYourBackgroundMaps,
                        bold: true)),
                Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: FutureBuilder<SharedPreferences>(
                        future: SharedPreferences.getInstance(),
                        builder: (context, snapshot) {
                          var localMaps = jsonDecode(snapshot.data != null
                              ? snapshot.data!.getString("customMaps") ?? "[]"
                              : "[]");

                          var allMapNames =
                              FemMaps.BACKGROUND_MAPS.keys.toList();
                          allMapNames.addAll(localMaps
                              .map<String>((m) => m["name"] as String)
                              .toList());

                          if (!allMapNames.contains(_mapsBackgroundName)) {
                            _mapsBackgroundName =
                                FemApi.DEFAULT_BACKGROUND_MAP_NAME;
                          }

                          return StatefulBuilder(builder: (context, setState) {
                            return DropdownButton<String>(
                                value: _mapsBackgroundName,
                                icon: const Icon(Icons.arrow_downward),
                                elevation: 16,
                                style:
                                    const TextStyle(color: Colors.lightGreen),
                                underline: Container(
                                  height: 2,
                                  color: Colors.lightGreen,
                                ),
                                selectedItemBuilder: (context) {
                                  return FemMaps.BACKGROUND_MAPS.keys
                                          .map<DropdownMenuItem<String>>(
                                              (String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(value),
                                        );
                                      }).toList() +
                                      (localMaps.isNotEmpty
                                          ? localMaps
                                              .map<DropdownMenuItem<String>>(
                                                  (value) {
                                              return DropdownMenuItem<String>(
                                                value: value["name"],
                                                child:
                                                    Text(value["name"] ?? ""),
                                              );
                                            }).toList()
                                          : <DropdownMenuItem<String>>[]) +
                                      [
                                        DropdownMenuItem<String>(
                                            value: "custom",
                                            child: Text(
                                                AppLocalizations.of(context)!
                                                    .addCustomMap))
                                      ];
                                },
                                onChanged: (String? value) async {
                                  if (value == "custom") {
                                    SmashDialogs.showWidgetListDialog(context,
                                        onOk: () async {
                                      var newLocalMaps = localMaps;

                                      newLocalMaps.removeWhere(
                                          (map) => map['name'] == mapName);

                                      localMaps.add({
                                        "name": mapName,
                                        "url": mapUrl,
                                        "layers": mapLayers,
                                        "subdomains": mapSubdomains,
                                        "epsg": mapEpsg,
                                        "format": mapFormat,
                                        "version": mapVersion,
                                        "isTms": isTms
                                      });

                                      snapshot.data!.setString("customMaps",
                                          jsonEncode(newLocalMaps));

                                      setState(() {
                                        _mapsBackgroundName = value;
                                      });
                                    },
                                        AppLocalizations.of(context)!
                                            .addCustomMap,
                                        [
                                          StatefulBuilder(
                                              builder: (context, setState) {
                                            return Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                Text("WMS"),
                                                Switch(
                                                    value: isTms,
                                                    onChanged: (
                                                      isOn,
                                                    ) {
                                                      setState(() {
                                                        isTms = isOn;
                                                      });
                                                    }),
                                                Text("TMS"),
                                              ],
                                            );
                                          }),
                                          TextFormField(
                                            decoration: InputDecoration(
                                              border: UnderlineInputBorder(),
                                              labelText:
                                                  AppLocalizations.of(context)!
                                                      .name,
                                            ),
                                            onChanged: (value) {
                                              setState(() {
                                                mapName = value;
                                              });
                                            },
                                          ),
                                          TextFormField(
                                            decoration: InputDecoration(
                                              border: UnderlineInputBorder(),
                                              labelText:
                                                  AppLocalizations.of(context)!
                                                      .url,
                                            ),
                                            onChanged: (value) {
                                              setState(() {
                                                mapUrl = value;
                                              });
                                            },
                                          ),
                                          if (!isTms)
                                            TextFormField(
                                              decoration: InputDecoration(
                                                border: UnderlineInputBorder(),
                                                labelText: AppLocalizations.of(
                                                        context)!
                                                    .layers,
                                                helper: Text(
                                                    AppLocalizations.of(
                                                            context)!
                                                        .layersHelper),
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  mapLayers = value;
                                                });
                                              },
                                            ),
                                          if (!isTms)
                                            TextFormField(
                                              decoration: InputDecoration(
                                                border: UnderlineInputBorder(),
                                                labelText: AppLocalizations.of(
                                                        context)!
                                                    .subdomains,
                                                helper: Text(
                                                    AppLocalizations.of(
                                                            context)!
                                                        .subdomainsHelper),
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  mapSubdomains = value;
                                                });
                                              },
                                            ),
                                          if (!isTms)
                                            TextFormField(
                                              decoration: InputDecoration(
                                                border: UnderlineInputBorder(),
                                                labelText: AppLocalizations.of(
                                                        context)!
                                                    .format,
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  mapFormat = value;
                                                });
                                              },
                                            ),
                                          if (!isTms)
                                            TextFormField(
                                              decoration: InputDecoration(
                                                border: UnderlineInputBorder(),
                                                labelText: AppLocalizations.of(
                                                        context)!
                                                    .version,
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  mapVersion = value;
                                                });
                                              },
                                            ),
                                          DropdownButton<String>(
                                              isExpanded: true,
                                              value: mapEpsg,
                                              items: [
                                                DropdownMenuItem<String>(
                                                    value: "3857",
                                                    child: Text("EPSG:3857")),
                                                DropdownMenuItem<String>(
                                                    value: "4326",
                                                    child: Text("EPSG:4326")),
                                              ],
                                              onChanged: (value) {
                                                setState(() {
                                                  mapEpsg = value ?? "";
                                                });
                                              }),
                                        ]);
                                  } else {
                                    // This is called when the user selects an item.
                                    await GpPreferences().setString(
                                        FemMaps.KEY_BACKGROUND_MAP, value!);
                                    setState(() {
                                      _mapsBackgroundName = value;
                                    });
                                  }
                                },
                                items: FemMaps.BACKGROUND_MAPS.keys
                                        .map<DropdownMenuItem<String>>(
                                            (String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(value),
                                      );
                                    }).toList() +
                                    (localMaps.isNotEmpty
                                        ? localMaps
                                            .map<DropdownMenuItem<String>>(
                                                (value) {
                                            return DropdownMenuItem<String>(
                                              value: value["name"],
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                      child: Text(
                                                          value["name"] ?? "")),
                                                  IconButton(
                                                      onPressed: () {
                                                        setState(() {
                                                          _mapsBackgroundName =
                                                              FemMaps
                                                                  .BACKGROUND_MAPS
                                                                  .keys
                                                                  .toList()[0];
                                                        });
                                                        localMaps.remove(value);
                                                        snapshot.data!
                                                            .setString(
                                                                "customMaps",
                                                                jsonEncode(
                                                                    localMaps));
                                                        setState(() {});
                                                      },
                                                      icon: Icon(Icons.delete))
                                                ],
                                              ),
                                            );
                                          }).toList()
                                        : <DropdownMenuItem<String>>[]) +
                                    [
                                      DropdownMenuItem<String>(
                                          value: "custom",
                                          child: Text(
                                              AppLocalizations.of(context)!
                                                  .addCustomMap))
                                    ]);
                          });
                        }))
              ],
            )
          ],
        ),
      ),
    );

    if (_isLandscape) {
      chartDaysWidget = SizedBox(
        width: double.infinity,
        height: 80,
        child: Card(
          margin: SmashUI.defaultMargin(),
          color: FemColors.mainBackground,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                      padding: const EdgeInsets.only(left: 20.0),
                      child: SmashUI.normalText(
                          AppLocalizations.of(context)!.chooseVisualizationDays,
                          bold: true)),
                  Padding(
                      padding: const EdgeInsets.only(left: 20.0),
                      child: SizedBox(
                        width: 180,
                        child: TextFormField(
                          enabled: true,
                          controller: _controller,
                          decoration: InputDecoration(
                            border: UnderlineInputBorder(),
                            labelText:
                                AppLocalizations.of(context)!.enterDaysNumber,
                          ),
                          keyboardType: TextInputType.number,
                          // initialValue: _chartDays.toString(),
                          onChanged: (String? value) async {
                            // This is called when the user selects an item.
                            int? intvalue = int.parse(value!);
                            await GpPreferences()
                                .setInt(FemApi.CHART_DAYS_NUMBER, intvalue);
                            setState(() {
                              _chartDays = intvalue;
                            });
                          },
                        ),
                      ))
                ],
              )
            ],
          ),
        ),
      );
    } else {
      chartDaysWidget = SizedBox(
        width: double.infinity,
        height: 300,
        child: Card(
            margin: SmashUI.defaultMargin(),
            color: FemColors.mainBackground,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: SmashUI.normalText(
                        AppLocalizations.of(context)!.chooseVisualizationDays,
                        bold: true)),
                Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: TextFormField(
                      enabled: true,
                      controller: _controller,
                      decoration: InputDecoration(
                        border: UnderlineInputBorder(),
                        labelText:
                            AppLocalizations.of(context)!.enterDaysNumber,
                      ),
                      keyboardType: TextInputType.number,
                      // initialValue: _chartDays.toString(),
                      onChanged: (String? value) async {
                        // This is called when the user selects an item.
                        int? intvalue = int.parse(value!);
                        await GpPreferences()
                            .setInt(FemApi.CHART_DAYS_NUMBER, intvalue);
                        setState(() {
                          _chartDays = intvalue;
                        });
                      },
                    ))
              ],
            )),
      );
    }

    return Scaffold(
        appBar: AppBar(
          title: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Icon(
                  iconData,
                  color: FemColors.mainBackground,
                ),
              ),
              Text(AppLocalizations.of(context)!.visualizationSettings),
            ],
          ),
          leadingWidth: 100,
          leading: Builder(
            builder: (BuildContext context) {
              return Row(
                children: [
                  IconButton(
                    onPressed: () async {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FemHomePage(
                              title: APP_NAME,
                            ),
                          ));
                    },
                    icon: const Icon(Icons.home),
                    tooltip: AppLocalizations.of(context)!.goHome,
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    tooltip: AppLocalizations.of(context)!.goBack,
                  ),
                ],
              );
            },
          ),
        ),
        body: SingleChildScrollView(
            child: Column(children: <Widget>[
          SizedBox(
              width: double.infinity,
              child: Card(
                  margin: SmashUI.defaultMargin(),
                  color: FemColors.mainBackground,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: SmashUI.normalText(
                                    AppLocalizations.of(context)!.language,
                                    bold: true)),
                            Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: DropdownButton<Locale>(
                                    value: Localizations.localeOf(context),
                                    icon: const Icon(Icons.arrow_downward),
                                    elevation: 16,
                                    style: const TextStyle(
                                        color: Colors.lightGreen),
                                    underline: Container(
                                      height: 2,
                                      color: Colors.lightGreen,
                                    ),
                                    onChanged: (Locale? value) async {
                                      if (value != null) {
                                        localeNotifier.setLocale(value);
                                        await GpPreferences().setString(
                                            FemApi.USER_LANG, value.toString());
                                        setState(() {
                                          _selectedLanguage = value;
                                        });
                                      }
                                    },
                                    items: AppLocalizations.supportedLocales
                                        .map((Locale locale) {
                                      return DropdownMenuItem<Locale>(
                                        value: locale,
                                        child: Text(locale.languageCode),
                                      );
                                    }).toList()))
                          ],
                        )
                      ]))),
          SizedBox(
              width: double.infinity,
              child: Card(
                  margin: SmashUI.defaultMargin(),
                  color: FemColors.mainBackground,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: SmashUI.normalText(
                                    AppLocalizations.of(context)!.showFieldsAs,
                                    bold: true)),
                            Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: DropdownButton<String>(
                                    value: _firstWindow,
                                    icon: const Icon(Icons.arrow_downward),
                                    elevation: 16,
                                    style: const TextStyle(
                                        color: Colors.lightGreen),
                                    underline: Container(
                                      height: 2,
                                      color: Colors.lightGreen,
                                    ),
                                    onChanged: (String? value) async {
                                      if (value != null) {
                                        await GpPreferences().setString(
                                            FemApi.APP_FIRST_WINDOW,
                                            value.toString());
                                        setState(() {
                                          _firstWindow = value;
                                        });
                                      }
                                    },
                                    items: [
                                      DropdownMenuItem<String>(
                                        value: "list",
                                        child: Text(
                                            AppLocalizations.of(context)!.list),
                                      ),
                                      DropdownMenuItem<String>(
                                        value: "map",
                                        child: Text(
                                            AppLocalizations.of(context)!.map),
                                      )
                                    ]))
                          ],
                        )
                      ]))),
          SizedBox(
            width: double.infinity,
            child: Card(
              margin: SmashUI.defaultMargin(),
              color: FemColors.mainBackground,
              child: Column(
                children: <Widget>[
                  CheckboxListTile(
                    title: SmashUI.normalText(
                        AppLocalizations.of(context)!.showPlantsInTheFieldMap,
                        bold: true),
                    subtitle: SmashUI.normalText(
                        AppLocalizations.of(context)!.showPlantsSubtitle),
                    value: _allPlants,
                    onChanged: (newValue) async {
                      await GpPreferences()
                          .setBoolean(FemApi.APP_ALL_PLANTS, newValue!);
                      setState(() {
                        _allPlants = newValue;
                      });
                    },
                    controlAffinity: ListTileControlAffinity
                        .leading, //  <-- leading Checkbox
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Card(
              margin: SmashUI.defaultMargin(),
              color: FemColors.mainBackground,
              child: Column(
                children: <Widget>[
                  CheckboxListTile(
                    title: SmashUI.normalText(
                        AppLocalizations.of(context)!.showRowsInTheFieldMap,
                        bold: true),
                    subtitle: SmashUI.normalText(
                        AppLocalizations.of(context)!.showRowsSubtitle),
                    value: _allRows,
                    onChanged: (newValue) async {
                      await GpPreferences()
                          .setBoolean(FemApi.APP_ALL_ROWS, newValue!);
                      setState(() {
                        _allRows = newValue;
                      });
                    },
                    controlAffinity: ListTileControlAffinity
                        .leading, //  <-- leading Checkbox
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Card(
              margin: SmashUI.defaultMargin(),
              color: FemColors.mainBackground,
              child: Column(
                children: <Widget>[
                  CheckboxListTile(
                    title: SmashUI.normalText(
                        AppLocalizations.of(context)!
                            .showPlantsInTheSubfieldMap,
                        bold: true),
                    subtitle: SmashUI.normalText(AppLocalizations.of(context)!
                        .showPlantsSubfieldSubtitle),
                    value: _subfieldPlants,
                    onChanged: (newValue) async {
                      await GpPreferences()
                          .setBoolean(FemApi.APP_SUBFIELD_PLANTS, newValue!);
                      setState(() {
                        _subfieldPlants = newValue;
                      });
                    },
                    controlAffinity: ListTileControlAffinity
                        .leading, //  <-- leading Checkbox
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Card(
              margin: SmashUI.defaultMargin(),
              color: FemColors.mainBackground,
              child: Column(
                children: <Widget>[
                  CheckboxListTile(
                    title: SmashUI.normalText(
                        AppLocalizations.of(context)!.showAllInformation,
                        bold: true),
                    subtitle: SmashUI.normalText(AppLocalizations.of(context)!
                        .showAllInformationAlsoDuplicated),
                    value: _allInfo,
                    onChanged: (newValue) async {
                      await GpPreferences()
                          .setBoolean(FemApi.APP_ALL_INFO, newValue!);
                      setState(() {
                        _allInfo = newValue;
                      });
                    },
                    controlAffinity: ListTileControlAffinity
                        .leading, //  <-- leading Checkbox
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Card(
              margin: SmashUI.defaultMargin(),
              color: FemColors.mainBackground,
              child: Column(
                children: <Widget>[
                  CheckboxListTile(
                    title: SmashUI.normalText(
                        AppLocalizations.of(context)!.showAllCharts,
                        bold: true),
                    subtitle: SmashUI.normalText(
                        AppLocalizations.of(context)!.showAllChartsSubtitle),
                    value: _allCharts,
                    onChanged: (newValue) async {
                      await GpPreferences()
                          .setBoolean(FemApi.APP_ALL_CHARTS, newValue!);
                      setState(() {
                        _allCharts = newValue;
                      });
                    },
                    controlAffinity: ListTileControlAffinity
                        .leading, //  <-- leading Checkbox
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Card(
              margin: SmashUI.defaultMargin(),
              color: FemColors.mainBackground,
              child: Column(
                children: <Widget>[
                  CheckboxListTile(
                    title: SmashUI.normalText(
                        AppLocalizations.of(context)!
                            .expandAllCollapsiblePanels,
                        bold: true),
                    value: _expandCollapsed,
                    onChanged: (newValue) async {
                      await GpPreferences()
                          .setBoolean(FemApi.APP_EXPAND_COLLAPSABLE, newValue!);
                      setState(() {
                        _expandCollapsed = newValue;
                      });
                    },
                    controlAffinity: ListTileControlAffinity
                        .leading, //  <-- leading Checkbox
                  )
                ],
              ),
            ),
          ),
          SizedBox(
              width: double.infinity,
              child: Card(
                  margin: SmashUI.defaultMargin(),
                  color: FemColors.mainBackground,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: SmashUI.normalText(
                                    AppLocalizations.of(context)!.rowsFilterAs,
                                    bold: true)),
                            Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: DropdownButton<String>(
                                    value: _rowFilter,
                                    icon: const Icon(Icons.arrow_downward),
                                    elevation: 16,
                                    style: const TextStyle(
                                        color: Colors.lightGreen),
                                    underline: Container(
                                      height: 2,
                                      color: Colors.lightGreen,
                                    ),
                                    onChanged: (String? value) async {
                                      if (value != null) {
                                        await GpPreferences().setString(
                                            FemApi.APP_ROW_FILTER,
                                            value.toString());
                                        setState(() {
                                          _rowFilter = value;
                                        });
                                      }
                                    },
                                    items: [
                                      DropdownMenuItem<String>(
                                        value: "multi",
                                        child: Text(
                                            AppLocalizations.of(context)!
                                                .multiRowFilter),
                                      ),
                                      DropdownMenuItem<String>(
                                        value: "single",
                                        child: Text(
                                            AppLocalizations.of(context)!
                                                .singleRowFilter),
                                      )
                                    ]))
                          ],
                        )
                      ]))),
          chartDaysWidget!,
          backgroundMapWidget!,
          SizedBox(
            width: double.infinity,
            child: Card(
              margin: SmashUI.defaultMargin(),
              color: FemColors.mainBackground,
              child: Column(
                children: <Widget>[
                  CheckboxListTile(
                    title: SmashUI.normalText(
                        AppLocalizations.of(context)!.allowMapRotation,
                        bold: true),
                    subtitle: SmashUI.normalText(AppLocalizations.of(context)!
                        .showAllInformationAlsoDuplicated),
                    value: _mapRotation,
                    onChanged: (newValue) async {
                      await GpPreferences()
                          .setBoolean(FemApi.MAP_ROTATION, newValue!);
                      setState(() {
                        _mapRotation = newValue;
                      });
                    },
                    controlAffinity: ListTileControlAffinity
                        .leading, //  <-- leading Checkbox
                  )
                ],
              ),
            ),
          ),
        ])));
  }
}

class CameraSetting extends StatefulWidget {
  static var iconData = MdiIcons.camera;

  @override
  CameraSettingState createState() {
    return CameraSettingState();
  }
}

class CameraSettingState extends State<CameraSetting> {
  //static final title = "Camera";
  //static final subtitle = "Camera Resolution";
  List<RemoteBandData> _remoteBandDataList = [];
  RemoteBandData? _selectedRemoteBandData;

  // SENSORS ARE DEISABLED AS LONG AS THE ONLY SENSOR IS THE DEVICE ITSELF
  // TO UNCOMMENT ALL PARTS WHEN A NEW SENSOR WILL BE ADDED
  // List<RemoteSensor> _remoteSensorList = [];
  // RemoteSensor? _selectedRemoteSensor;

  @override
  Widget build(BuildContext context) {
// get remote band data info
    String? remoteBandDataJson =
        GpPreferences().getStringSync(FemApi.FEMAPI_KEY_REMOTEBAND, null);
    if (remoteBandDataJson != null) {
      List<dynamic> remoteBandDataMapsList = jsonDecode(remoteBandDataJson);
      _remoteBandDataList = remoteBandDataMapsList
          .map((e) => RemoteBandData().populateFromMap(e))
          .toList();
    }
    String? selectedRemoteBandDataJson = GpPreferences()
        .getStringSync(FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED, null);
    if (selectedRemoteBandDataJson != null) {
      _selectedRemoteBandData = RemoteBandData()
          .populateFromMap(jsonDecode(selectedRemoteBandDataJson));
    } else {
      _selectedRemoteBandData = _remoteBandDataList[0];
      GpPreferences().getStringSync(FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED,
          _selectedRemoteBandData!.toJsonString());
    }

    // get remote sensor data info
    // String? remoteSensorJson =
    //     GpPreferences().getStringSync(FemApi.FEMAPI_KEY_REMOTESENSOR, null);
    // if (remoteSensorJson != null) {
    //   List<dynamic> remoteSensorMapsList = jsonDecode(remoteSensorJson);
    //   _remoteSensorList = remoteSensorMapsList
    //       .map((e) => RemoteSensor().populateFromMap(e))
    //       .toList();
    // }
    // String? selectedRemoteSensorJson = GpPreferences()
    //     .getStringSync(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);
    // if (selectedRemoteSensorJson != null) {
    //   _selectedRemoteSensor =
    //       RemoteSensor().populateFromMap(jsonDecode(selectedRemoteSensorJson));
    // } else if (_remoteSensorList.isNotEmpty) {
    //   _selectedRemoteSensor = _remoteSensorList[0];
    //   GpPreferences().setString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED,
    //       _selectedRemoteSensor!.toJsonString());
    // }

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

    String frameWidthString = "";
    if (frameWidth != null) {
      if (frameWidth == 0) {
        frameWidthString = "";
      } else {
        frameWidthString = frameWidth.toString();
      }
    }
    String frameHeightString = "";
    if (frameHeight != null) {
      if (frameHeight == 0) {
        frameHeightString = "";
      } else {
        frameHeightString = frameHeight.toString();
      }
    }

    var p = SmashUI.DEFAULT_PADDING;

    return Scaffold(
      appBar: new AppBar(
        title: Row(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Icon(
                CameraSetting.iconData,
                color: FemColors.mainBackground,
              ),
            ),
            Text(AppLocalizations.of(context)!.camera),
          ],
        ),
        leadingWidth: 100,
        leading: Builder(
          builder: (BuildContext context) {
            return Row(
              children: [
                IconButton(
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FemHomePage(
                            title: APP_NAME,
                          ),
                        ));
                  },
                  icon: const Icon(Icons.home),
                  tooltip: AppLocalizations.of(context)!.goHome,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  tooltip: AppLocalizations.of(context)!.goBack,
                ),
              ],
            );
          },
        ),
      ),
      body: Column(
        children: <Widget>[
          Card(
            margin: SmashUI.defaultMargin(),
            // elevation: SmashUI.DEFAULT_ELEVATION,
            color: FemColors.mainBackground,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(MdiIcons.camera),
                  title: SmashUI.titleText(
                    AppLocalizations.of(context)!.resolution,
                    bold: true,
                    color: FemColors.mainDecorations,
                  ), //"Resolution"
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: SmashUI.defaultTBPadding(),
                        child: Text(
                          AppLocalizations.of(context)!.cameraResolution,
                          textAlign: TextAlign.justify,
                        ),
                      ),
                      DropdownButton<String>(
                        value: resolutionValue,
                        isExpanded: false,
                        items: [
                          DropdownMenuItem(
                            child: Container(
                              child: Text(
                                CameraResolutions.HIGH,
                                textAlign: TextAlign.center,
                              ),
                              width: 200,
                            ),
                            value: CameraResolutions.HIGH,
                          ),
                          DropdownMenuItem(
                            child: Container(
                              child: Text(
                                CameraResolutions.MEDIUM,
                                textAlign: TextAlign.center,
                              ),
                              width: 200,
                            ),
                            value: CameraResolutions.MEDIUM,
                          ),
                          DropdownMenuItem(
                            child: Container(
                              child: Text(
                                CameraResolutions.LOW,
                                textAlign: TextAlign.center,
                              ),
                              width: 200,
                            ),
                            value: CameraResolutions.LOW,
                          ),
                        ],
                        onChanged: (selected) async {
                          await GpPreferences().setString(
                              SmashPreferencesKeys.KEY_CAMERA_RESOLUTION,
                              selected!);
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: Icon(MdiIcons.cameraSwitchOutline),
                  title: SmashUI.titleText(
                    AppLocalizations.of(context)!.frame,
                    bold: true,
                    color: FemColors.mainDecorations,
                  ), // Text(SL.of(context).settings_frame), //"Frame"
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(top: p, bottom: p, right: p),
                        child: EditableTextField(
                          AppLocalizations.of(context)!.width,
                          frameWidthString,
                          (res) async {
                            if (res == null || res.isEmpty) {
                              res = "0";
                            }
                            await GpPreferences().setInt(
                                SmashPreferencesKeys.KEY_CAMERA_FRAME_W,
                                int.parse(res));
                            setState(() {
                              frameWidth = int.parse(res!);
                            });
                          },
                          validationFunction: (text) {
                            if (text == null || text.isEmpty) {
                              return null;
                            }
                            int? w = int.tryParse(text);
                            if (w != null) {
                              return null;
                            } else {
                              return AppLocalizations.of(context)!
                                  .widthNeedsToBeInteger;
                            }
                          },
                          textColor: FemColors.mainTextColor,
                          buttonColor: FemColors.mainDecorationsDarker,
                          withLabel: true,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: p, bottom: p, right: p),
                        child: EditableTextField(
                          AppLocalizations.of(context)!.height,
                          frameHeightString,
                          (res) async {
                            if (res == null || res.isEmpty) {
                              res = "0";
                            }
                            await GpPreferences().setInt(
                                SmashPreferencesKeys.KEY_CAMERA_FRAME_H,
                                int.parse(res));
                            setState(() {
                              frameHeight = int.parse(res!);
                            });
                          },
                          validationFunction: (text) {
                            if (text == null || text.isEmpty) {
                              return null;
                            }
                            int? h = int.tryParse(text);
                            if (h != null) {
                              return null;
                            } else {
                              return AppLocalizations.of(context)!
                                  .heightNeedsToBeInteger;
                            }
                          },
                          textColor: FemColors.mainTextColor,
                          buttonColor: FemColors.mainDecorationsDarker,
                          withLabel: true,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: <Widget>[
                          SmashUI.normalText(
                              AppLocalizations.of(context)!.color),
                          Expanded(
                              child: Padding(
                            padding: const EdgeInsets.only(
                              left: SmashUI.DEFAULT_PADDING,
                              right: SmashUI.DEFAULT_PADDING,
                            ),
                            child: ColorPickerButton(
                                Color(ColorExt(frameColor!).value),
                                (newColor) async {
                              var newColorStr = ColorExt.asHex(newColor);
                              await GpPreferences().setString(
                                  SmashPreferencesKeys.KEY_CAMERA_FRAME_COLOR,
                                  newColorStr);
                              setState(() {});
                            }),
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Card(
                      margin: SmashUI.defaultMargin(),
                      color: FemColors.mainBackground,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            FutureBuilder(
                                builder: (context, projectSnap) {
                                  if (projectSnap.hasError) {
                                    return SmashUI.errorWidget(
                                        projectSnap.error.toString());
                                  } else if (projectSnap.connectionState ==
                                          ConnectionState.none ||
                                      projectSnap.data == null) {
                                    return SmashCircularProgress(
                                        label: AppLocalizations.of(context)!
                                            .loadingData);
                                  }
                                  List<Widget> rows =
                                      projectSnap.data! as List<Widget>;

                                  return SingleChildScrollView(
                                    child: Column(
                                      children: rows,
                                    ),
                                  );
                                },
                                future: getCameraBands(context))
                          ])),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<List<Widget>> getCameraBands(BuildContext context) async {
    // FemProjectState projectState =
    //     Provider.of<FemProjectState>(context, listen: false);
    bool _isLandscape = !ScreenUtilities.isPortrait(context);
    if (_isLandscape) {
      return <Widget>[
        if (_selectedRemoteBandData != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: SmashUI.normalText(
                      AppLocalizations.of(context)!.chooseTypeOfBandData,
                      bold: true)),
              Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: DropdownButton<RemoteBandData>(
                    value: _selectedRemoteBandData,
                    icon: const Icon(Icons.arrow_downward),
                    elevation: 16,
                    style: const TextStyle(color: Colors.lightGreen),
                    underline: Container(
                      height: 2,
                      color: Colors.lightGreen,
                    ),
                    onChanged: (RemoteBandData? value) async {
                      // This is called when the user selects an item.
                      _selectedRemoteBandData = value!;
                      await GpPreferences().setString(
                          FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED,
                          _selectedRemoteBandData!.toJsonString());
                      setState(() {});
                    },
                    items: _remoteBandDataList
                        .map<DropdownMenuItem<RemoteBandData>>(
                            (RemoteBandData band) {
                      return DropdownMenuItem<RemoteBandData>(
                        value: band,
                        child: Text(band.name),
                      );
                    }).toList(),
                  ))
            ],
          ),
        // if (_selectedRemoteSensor != null)
        //   Row(
        //     crossAxisAlignment: CrossAxisAlignment.center,
        //     children: [
        //       Padding(
        //           padding: const EdgeInsets.only(left: 20.0),
        //           child: SmashUI.normalText(
        //               AppLocalizations.of(context)!.chooseTypeOfSensor,
        //               bold: true)),
        //       Padding(
        //           padding: const EdgeInsets.only(left: 20.0),
        //           child: DropdownButton<RemoteSensor>(
        //             value: _selectedRemoteSensor,
        //             icon: const Icon(Icons.arrow_downward),
        //             elevation: 16,
        //             style: const TextStyle(color: Colors.lightGreen),
        //             underline: Container(
        //               height: 2,
        //               color: Colors.lightGreen,
        //             ),
        //             onChanged: (RemoteSensor? value) async {
        //               // This is called when the user selects an item.
        //               _selectedRemoteSensor = value!;
        //               await GpPreferences().setString(
        //                   FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED,
        //                   _selectedRemoteSensor!.toJsonString());
        //               setState(() {});
        //             },
        //             items: _remoteSensorList
        //                 .map<DropdownMenuItem<RemoteSensor>>(
        //                     (RemoteSensor sensor) {
        //               return DropdownMenuItem<RemoteSensor>(
        //                 value: sensor,
        //                 child: Text(sensor.name),
        //               );
        //             }).toList(),
        //           ))
        //     ],
        //   )
      ];
    } else {
      return <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (_selectedRemoteBandData != null)
              Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: SmashUI.normalText(
                      AppLocalizations.of(context)!.chooseTypeOfBandData,
                      bold: true)),
            if (_selectedRemoteBandData != null)
              Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: DropdownButton<RemoteBandData>(
                    value: _selectedRemoteBandData,
                    icon: const Icon(Icons.arrow_downward),
                    elevation: 16,
                    style: const TextStyle(color: Colors.lightGreen),
                    underline: Container(
                      height: 2,
                      color: Colors.lightGreen,
                    ),
                    onChanged: (RemoteBandData? value) async {
                      // This is called when the user selects an item.
                      _selectedRemoteBandData = value!;
                      await GpPreferences().setString(
                          FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED,
                          _selectedRemoteBandData!.toJsonString());
                      setState(() {});
                    },
                    items: _remoteBandDataList
                        .map<DropdownMenuItem<RemoteBandData>>(
                            (RemoteBandData band) {
                      return DropdownMenuItem<RemoteBandData>(
                        value: band,
                        child: Text(band.name),
                      );
                    }).toList(),
                  )),
            // if (_selectedRemoteSensor != null)
            //   Padding(
            //       padding: const EdgeInsets.only(left: 20.0),
            //       child: SmashUI.normalText(
            //           AppLocalizations.of(context)!.chooseTypeOfSensor,
            //           bold: true)),
            // if (_selectedRemoteSensor != null)
            //   Padding(
            //       padding: const EdgeInsets.only(left: 20.0),
            //       child: DropdownButton<RemoteSensor>(
            //         value: _selectedRemoteSensor,
            //         icon: const Icon(Icons.arrow_downward),
            //         elevation: 16,
            //         style: const TextStyle(color: Colors.lightGreen),
            //         underline: Container(
            //           height: 2,
            //           color: Colors.lightGreen,
            //         ),
            //         onChanged: (RemoteSensor? value) async {
            //           // This is called when the user selects an item.
            //           _selectedRemoteSensor = value!;
            //           await GpPreferences().setString(
            //               FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED,
            //               _selectedRemoteSensor!.toJsonString());
            //           setState(() {});
            //         },
            //         items: _remoteSensorList
            //             .map<DropdownMenuItem<RemoteSensor>>(
            //                 (RemoteSensor sensor) {
            //               return DropdownMenuItem<RemoteSensor>(
            //                 value: sensor,
            //                 child: Text(sensor.name),
            //               );
            //             }).toList(),
            //       ))
          ],
        )
      ];
    }
  }
}
