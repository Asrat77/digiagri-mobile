import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/CacheHandler.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/cache_handler_web.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CreateAccountView.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/FieldsListPage.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:sembast/src/type.dart' as SB;
import 'package:sembast/sembast_io.dart' as SBIO;
import 'package:smashlibs/generated/l10n.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:path/path.dart' hide context;
import 'package:flutter/gestures.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
        PointerDeviceKind.trackpad
      };
}

class LocaleNotifier extends ChangeNotifier {
  Locale _locale = Locale("en");

  LocaleNotifier() {
    _loadLocaleFromPreferences();
  }

  Locale get locale => _locale;

  void setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    await _saveLocaleToPreferences(locale);
  }

  void _loadLocaleFromPreferences() async {
    String localeCode =
        await GpPreferences().getString(FemApi.USER_LANG) ?? 'en';
    _locale = Locale(localeCode);
    notifyListeners();
  }

  Future<void> _saveLocaleToPreferences(Locale locale) async {
    await GpPreferences().setString('locale', locale.languageCode);
  }
}

void main() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    return true;
  };
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(
      create: (context) => LocaleNotifier(),
    ),
  ], child: getMainWidget()));
}

MultiProvider getMainWidget() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => FemProjectState()),
      ChangeNotifierProvider(create: (_) => GenericReloader()),
      ChangeNotifierProvider(create: (_) => FemGpsState()),
      ChangeNotifierProvider(create: (_) => GpsState()),
      ChangeNotifierProvider(create: (_) => FemSelectionState()),
      ChangeNotifierProvider(create: (_) => SmashMapBuilder()),
      ChangeNotifierProvider(create: (_) => SmashMapState()),
      ChangeNotifierProvider(create: (_) => GeometryEditorState()),
      ChangeNotifierProvider(create: (_) => FormUrlItemsState()),
      ChangeNotifierProvider(create: (_) => CameraState()),
    ],
    child: const FemFieldsApp(),
  );
}

/// Main Application entry point.
///
/// Defines themes and general configurations.
class FemFieldsApp extends StatelessWidget {
  const FemFieldsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleNotifier>(builder: (context, localeNotifier, child) {
      return MaterialApp(
        locale: localeNotifier.locale,
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...SLL.localizationsDelegates,
        ],
        supportedLocales: [
          ...AppLocalizations.supportedLocales,
          ...SLL.supportedLocales,
        ],
        title: APP_NAME,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: FemColors.mainDecorations,
            background: FemColors.mainBackground,
            primary: FemColors.mainDecorations,
            // secondary: FemColors.mainSelection,
            brightness: Brightness.light,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: FemColors.mainDecorations,
            foregroundColor: FemColors.mainBackground,
            titleTextStyle: TextStyle(
              color: FemColors.mainBackground,
              fontWeight: FontWeight.bold,
              fontSize: SmashUI.BIG_SIZE,
            ),
          ),
          bottomAppBarTheme: BottomAppBarThemeData(
            color: FemColors.mainDecorations,
          ),
          tabBarTheme: TabBarThemeData(
              labelColor: FemColors.mainBackground,
              unselectedLabelColor: Colors.grey.shade400),
          cardTheme: CardThemeData(
            surfaceTintColor: FemColors.mainBackground,
            color: FemColors.mainBackground,
          ),
          drawerTheme: DrawerThemeData(
            backgroundColor: FemColors.mainBackground,
            surfaceTintColor: FemColors.mainBackground,
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: FemColors.mainBackground,
            shape: BeveledRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
              side: BorderSide(
                color: FemColors.mainDecorations,
                width: 2.0,
              ),
            ),
            surfaceTintColor: FemColors.mainBackground,
            titleTextStyle: TextStyle(
              color: FemColors.mainDecorations,
              fontWeight: FontWeight.bold,
              fontSize: SmashUI.BIG_SIZE,
            ),
          ),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        debugShowMaterialGrid: false,
        debugShowCheckedModeBanner: false,
        showPerformanceOverlay: false,
        scrollBehavior: AppScrollBehavior(),
        home: WelcomeWidget(
          key: UniqueKey(),
        ),
      );
    });
  }
}

/// The welcome widget uses [ProgressTile]s to give a feedback on mandatory
/// actions that need to take place in async mode for the app to work properly.
/// Once all actions are passed, the main application page is loaded.
class WelcomeWidget extends StatefulWidget {
  const WelcomeWidget({Key? key}) : super(key: key);

  @override
  WelcomeWidgetState createState() => WelcomeWidgetState();
}

class WelcomeWidgetState extends State<WelcomeWidget>
    with WidgetsBindingObserver {
  ValueNotifier<int> orderNotifier = ValueNotifier<int>(0);

  /// modify this number if the app is going to require more permissions
  var finalOrder = 3;

  bool _initFinished = false;
  CameraState? cameraState;

  @override
  void initState() {
    cameraState = Provider.of<CameraState>(context, listen: false);

    super.initState();
    WidgetsBinding.instance.addObserver(this);

    orderNotifier.addListener(() {
      if (orderNotifier.value == finalOrder) {
        _initFinished = true;
        setState(() {});
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (cameraState != null) {
      cameraState!.init(context);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget widgetToLoad;
    if (_initFinished) {
      // load projects page
      widgetToLoad = FemHomePage(
        title: APP_NAME,
        key: UniqueKey(),
      );
    } else {
      // show ongoing progress
      widgetToLoad = Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.welcome,
            textAlign: TextAlign.center,
          ),
        ),
        body: ListView(
          children: <Widget>[
            ProgressTile(
                MdiIcons.crosshairsGps,
                AppLocalizations.of(context)!.checkingLocationPermission,
                AppLocalizations.of(context)!.locationPermissionHandled,
                orderNotifier,
                0,
                _handleLocationPermission),
            ProgressTile(
              MdiIcons.cog,
              AppLocalizations.of(context)!.loadingPreferences,
              AppLocalizations.of(context)!.preferencesLoaded,
              orderNotifier,
              1,
              _handlePreferences,
            ),
            ProgressTile(
              MdiIcons.crosshairsGps,
              AppLocalizations.of(context)!.enablingGps,
              AppLocalizations.of(context)!.gpsEnabled,
              orderNotifier,
              2,
              _enableGps,
            ),
          ],
        ),
      );
    }

    return widgetToLoad;
  }

  Future<String?> _handleLocationPermission(BuildContext context) async {
    try {
      if (!SmashPlatform.isDesktop()) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission != LocationPermission.whileInUse) {
          LocationPermission permission = await Geolocator.requestPermission();
          if (permission != LocationPermission.whileInUse) {
            return null;
          }
        }
      }
      return null;
    } on Exception {
      var msg =
          AppLocalizations.of(context)!.errorWhileGettingLocationPermission;
      return msg;
    }
  }

  Future<String?> _handlePreferences(BuildContext context) async {
    try {
      await GpPreferences().initialize();

      // also init the cache
      if (kIsWeb) {
        await SmashCache().init(WebDigiAgriCache());
      } else {
        await SmashCache().init(DigiAgriCache());
      }

      return null;
    } on Exception catch (error, stackTrace) {
      debugPrint("GpPreferences initialize failed: $error");
      debugPrint("GpPreferences stack: $stackTrace");
      var msg = AppLocalizations.of(context)!.errorWhileReadingPreferences;
      return msg;
    }
  }

  Future<String?> _enableGps(BuildContext context) async {
    try {
      GpsState smashGpsState = Provider.of<GpsState>(context, listen: false);
      smashGpsState.init();
      FemGpsState gpsState = Provider.of<FemGpsState>(context, listen: false);
      gpsState.init(proxyGpsState: smashGpsState);
    } on Exception {
      var msg = AppLocalizations.of(context)!.errorWhileEnablingGps;
      return msg;
    }

    return null;
  }
}

/// The Main Page of the application.
///
/// Shows the list of available farm objects.
class FemHomePage extends StatefulWidget {
  const FemHomePage({Key? key, required this.title}) : super(key: key);
  final String title;

  @override
  State<FemHomePage> createState() => _FemHomePageState();
}

class _FemHomePageState extends State<FemHomePage> {
  late double _screenWidth;

  @override
  Widget build(BuildContext context) {
    return Consumer<GenericReloader>(builder: (context, provObject, child) {
      return Consumer<FemProjectState>(builder: (context, projectState, child) {
        _screenWidth = ScreenUtilities.getWidth(context);
        Widget? mainWidget;
        if (projectState.getToken() == null) {
          mainWidget = Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: SmashUI.errorWidget(
                    AppLocalizations.of(context)!
                        .pleaseLoginToTheServerInTheSettingsPageToUseTheApp,
                  ),
                ),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(backgroundColor: Colors.green),
                    child: Text(
                      AppLocalizations.of(context)!.goToLogInSettingsPage,
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () async {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ServerSettings()));
                    },
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextButton(
                      style: TextButton.styleFrom(backgroundColor: Colors.grey),
                      child: SmashUI.normalText(
                        AppLocalizations.of(context)!.registerNewUser,
                        color: FemColors.mainBackground,
                        bold: true,
                      ),
                      onPressed: () async {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => CreateAccountPage()));
                      },
                    ),
                  ),
                ),
              ]);
        } else {
          mainWidget = farmWidget(projectState);
        }

        return Scaffold(
          appBar: AppBar(
            title: Padding(
              padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
              child: SmashUI.titleText(APP_NAME,
                  bold: true, color: FemColors.mainBackground),
            ),
            actions: [
              Tooltip(
                message: "Add a new farm",
                child: IconButton(
                  icon: Icon(Icons.add_circle_outline_outlined),
                  onPressed: () async {
                    FemProjectState projectState =
                        Provider.of<FemProjectState>(context, listen: false);

                    var femApi = projectState.getFemApi();

                    var error = <String, dynamic>{};
                    int? id = await femApi!.getUserId(error: error);
                    if (error.isNotEmpty) {
                      var msg = error["error"];
                      SmashDialogs.showErrorDialog(context, msg);
                      return;
                    }

                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => GenericFormView(
                                  FemFormNames.FARMS,
                                  -1,
                                  canEdit: true,
                                  editMode: true,
                                  doScaffold: true,
                                  initialData: {
                                    "manager": [id],
                                    "users": [id]
                                  },
                                  excludeKeys: [
                                    "manager",
                                    "users",
                                  ],
                                )));

                    setState(() {});
                  },
                ),
              ),
            ],
          ),
          body: mainWidget,
          drawer: Drawer(
              child: ListView(
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                color: FemColors.mainBackground,
                child: DrawerHeader(child: Image.asset("assets/logo.png")),
              ),
              Column(children: FemUI.getDrawerTilesList(context)),
            ],
          )),
        );
      });
    });
  }

  Widget farmWidget(FemProjectState projectState) {
    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        List<Widget> rows = projectSnap.data! as List<Widget>;
        return SingleChildScrollView(
          child: Column(
            children: rows,
          ),
        );
      },
      future: getFarms(context, projectState),
    );
  }

  Future<List<Widget>> getFarms(
      BuildContext context, FemProjectState projectState) async {
    List<Widget> widgets = [];

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return widgets;
    }
    var error = <String, dynamic>{};
    List<Farm> farmsList = await femApi.getFarms(error: error);
    if (error.isNotEmpty) {
      var msg = error["error"];
      return [SmashUI.errorWidget(msg)];
    }

    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
    for (var farm in farmsList) {
      if (farm.id == null) {
        continue;
      }
      Widget? imageWidget;
      if (farm.imageB64 == null || farm.imageB64!.isEmpty) {
        imageWidget = Icon(
          MdiIcons.barn,
          size: imagesWidth,
          color: FemColors.mainDecorations,
        );
      } else {
        imageWidget = Image.memory(
          base64Decode(farm.imageB64!),
          width: imagesWidth,
        );
      }

      List<Widget> infos = [];
      final addressParts = <String>[];
      if (farm.address != null && farm.address!.isNotEmpty) {
        addressParts.add(farm.address!);
      }
      if (farm.kebele != null && farm.kebele!.isNotEmpty) {
        addressParts.add(farm.kebele!);
      }
      if (farm.woreda != null && farm.woreda!.isNotEmpty) {
        addressParts.add(farm.woreda!);
      } else if (farm.municipality != null && farm.municipality!.isNotEmpty) {
        addressParts.add(farm.municipality!);
      }
      if (farm.zone != null && farm.zone!.isNotEmpty) {
        addressParts.add(farm.zone!);
      }
      if (farm.region != null && farm.region!.isNotEmpty) {
        addressParts.add(farm.region!);
      }
      if (addressParts.isNotEmpty) {
        String text =
            "${AppLocalizations.of(context)!.address}: ${addressParts.join(", ")}";
        infos.add(SmashUI.normalText(text));
      }
      if (farm.turmi_id != null && farm.turmi_id!.isNotEmpty) {
        infos.add(SmashUI.normalText("TURMI ID: ${farm.turmi_id}"));
      }
      if (farm.website != null) {
        infos.add(SmashUI.normalText(
            "${AppLocalizations.of(context)!.website}: ${farm.website}"));
      }
      if (farm.email != null) {
        infos.add(SmashUI.normalText(
            "${AppLocalizations.of(context)!.email}: ${farm.email}"));
      }
      Widget farmInfoWidget = ListTile(
        contentPadding: const EdgeInsets.all(15),
        title: SmashUI.titleText(farm.name,
            bold: true, color: FemColors.mainDecorations),
        subtitle: Row(
          children: [
            Tooltip(
              message: AppLocalizations.of(context)!.showFarmInfo,
              child: IconButton(
                onPressed: () {
                  FormUrlItemsSetterHelper.setFarmSilently(context, farm.id);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => GenericFormView(
                                FemFormNames.FARMS,
                                farm.id ?? -1,
                                canEdit: true,
                                editMode: false,
                                doScaffold: true,
                                // excludeKeys: ["users", "type"],
                              )));
                },
                icon: Icon(
                  Icons.info_outline,
                  color: FemColors.mainDecorations,
                  size: 38,
                ),
              ),
            ),
          ],
        ),
      );

      var row = Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: Container(
          decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
            width: 2,
            color: FemColors.mainDecorations,
          ))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              imageWidget,
              Expanded(
                flex: 3,
                child: farmInfoWidget,
              ),
              IconButton(
                  iconSize: imagesWidth / 2.0,
                  color: FemColors.mainDecorations,
                  onPressed: () {
                    FemSelectionState selectionState =
                        Provider.of<FemSelectionState>(context, listen: false);
                    selectionState.onFarmSelection(farm);

                    FormUrlItemsSetterHelper.setFarmSilently(context, farm.id);

                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => FieldsListPage()));
                  },
                  icon: Icon(MdiIcons.play))
            ],
          ),
        ),
      );
      widgets.add(row);
    }

    // TODO try to fix now it give a problem if there is only one farm
    // if (widgets.length == 1) {
    //   // schedule to enter directly into that farm
    //   // this is triggered once build has done
    //   FemSelectionState selectionState =
    //       Provider.of<FemSelectionState>(context, listen: false);
    //   selectionState.onFarmSelection(farmsList[0]);

    //   FormUrlItemsSetterHelper.setFarmSilently(context, farmsList[0].id);
    //   Future.microtask(() => Navigator.push(
    //         context,
    //         MaterialPageRoute(builder: (context) => FieldsListPage()),
    //       ));
    // }
    return widgets;
  }
}
