import 'dart:async';
import 'dart:convert';

import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart' hide Form;
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

/// The project state model used with the provider to be available throughout the app.
///
/// From here the [FemApi] can be accessed, the token can be set and retrieved,
/// the login can be performed to get a token.
class FemProjectState extends ChangeNotifier {
  String? _authToken;
  FemApi? _femApi;

  /// Set the [FemApi] object and notify all listerens.
  void setFemApi(FemApi? api) {
    _femApi = api;
    notifyListeners();
  }

  /// Main getter for the API object.
  FemApi? getFemApi() {
    if (_femApi == null || _femApi!.getBaseUrl() == null) {
      String? token = getToken();
      String? serverUser = GpPreferences()
          .getStringSync(FemApi.FEMAPI_KEY_USERNAME, FemDefaultConfig.userName);
      String? serverPwd = GpPreferences()
          .getStringSync(FemApi.FEMAPI_KEY_PASSWORD, FemDefaultConfig.password);
      String? serverUrl = GpPreferences()
          .getStringSync(FemApi.FEMAPI_KEY_BASEURL, FemDefaultConfig.url);

      Map config = {
        FemApi.FEMAPI_KEY_USERNAME: serverUser,
        FemApi.FEMAPI_KEY_PASSWORD: serverPwd,
        FemApi.FEMAPI_KEY_BASEURL: serverUrl,
        FemApi.FEMAPI_KEY_TOKEN: token,
      };
      _femApi = FemApi();
      _femApi!.setConfiguration(config);
    }
    return _femApi;
  }

  /// Set the authetication token.
  ///
  /// Also safe it in the preferences and notify listeners.
  void setToken(String? token) {
    _authToken = token;

    if (_authToken != null) {
      GpPreferences().setString(FemApi.FEMAPI_KEY_TOKEN, _authToken!);
      notifyListeners();
    }
  }

  /// Get the authentication token from the preferences.
  ///
  /// If not available, null is returned.
  String? getToken() {
    _authToken ??= GpPreferences().getStringSync(FemApi.FEMAPI_KEY_TOKEN, null);
    return _authToken;
  }

  /// Perform a login with user and pwd to retrieve a token.
  Future<String?> login(BuildContext context) async {
    // clear the complete cache when logging in
    await SmashCache().clear();

    GpPreferences().remove(FemApi.FEMAPI_KEY_TOKEN);
    String? serverUser =
        GpPreferences().getStringSync(FemApi.FEMAPI_KEY_USERNAME, null);
    String? serverPwd =
        GpPreferences().getStringSync(FemApi.FEMAPI_KEY_PASSWORD, null);
    String? serverUrl =
        GpPreferences().getStringSync(FemApi.FEMAPI_KEY_BASEURL, null);

    if (serverPwd != null && serverUser != null && serverUrl != null) {
      Map config = {
        FemApi.FEMAPI_KEY_USERNAME: serverUser,
        FemApi.FEMAPI_KEY_PASSWORD: serverPwd,
        FemApi.FEMAPI_KEY_BASEURL: serverUrl,
      };

      var authenticator = TokenAuthentication();
      authenticator.setConfiguration(config);
      String? token;
      try {
        token = await authenticator.getToken();
      } on StateError catch (e) {
        return e.message;
      } catch (e) {
        return AppLocalizations.of(context)!.unableGetToken +
            "${e.toString()}.";
      }
      FemProjectState femProjectState =
          Provider.of<FemProjectState>(context, listen: false);
      FemApi femApi = femProjectState.getFemApi()!;
      femApi.setConfiguration(config);
      setFemApi(femApi);
      setToken(token);

      // also download sensors and devices
      List<RemoteBandData> remoteBands = await femApi.getRemoteBands();
      if (remoteBands.isNotEmpty) {
        var rmList = remoteBands.map((rm) => rm.toMap()).toList();
        String jsonString = jsonEncode(rmList);
        await GpPreferences()
            .setString(FemApi.FEMAPI_KEY_REMOTEBAND, jsonString);

        var defaultRempoteBand = remoteBands.where((b) => b.id == 1).first;
        await GpPreferences().setString(FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED,
            defaultRempoteBand.toJsonString());
      }
      // List<RemoteSensor> remoteSensors = await femApi.getRemoteSensors();
      // if (remoteSensors.isNotEmpty) {
      //   var rmList = remoteSensors.map((rm) => rm.toMap()).toList();
      //   String jsonString = jsonEncode(rmList);
      //   await GpPreferences()
      //       .setString(FemApi.FEMAPI_KEY_REMOTESENSOR, jsonString);
      // }

      // also get the forms
      var errors = <String, dynamic>{};
      List<FemForm> forms = await femApi.getForms(error: errors);
      print("Downloaded ${forms.length} forms.");
      // int index = 0;
      // for (var form in forms) {
      //   print("Form $index: ${jsonDecode(form.json)['formname']}");
      //   index++;
      // }
      if (errors.isNotEmpty) {
        return errors["error"];
        // return "Unable to download forms definitions. Please contact your administrator.";
      } else {
        await FemForm.saveForms(forms);
      }

      return null;
    } else {
      return AppLocalizations.of(context)!.pleaseFillNecessaryParametersLogin;
    }
  }
}

/// Current Gps Status.
///
/// Provides tracking of position and parameters related to GPS state.
class FemGpsState extends ChangeNotifier {
  StreamSubscription<Position>? positionStream;
  Position? lastPosition;
  int lastPositionTs = 0;
  int positionDelta = 0;

  /// Initialize the gps listener, if not already done.
  init({GpsState? proxyGpsState}) {
    if (positionStream == null && !SmashPlatform.isDesktop()) {
      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.best,
      );

      positionStream =
          Geolocator.getPositionStream(locationSettings: locationSettings)
              .listen((Position? position) {
        if (position != null) {
          var ts = DateTime.now().millisecondsSinceEpoch;
          positionDelta = ts - lastPositionTs;
          lastPositionTs = ts;
          onPositionUpdate(position);

          if (proxyGpsState != null) {
            proxyGpsState.statusQuiet = GpsStatus.ON_WITH_FIX;
            proxyGpsState.lastGpsPosition = SmashPosition.fromCoords(
              position.longitude,
              position.latitude,
              position.timestamp.millisecondsSinceEpoch.toDouble(),
            );
          }
        }
      });
    }
  }

  /// Returns `true` if the gps showed signs of life in the previous 10 seconds.
  bool hasFix() {
    if (SmashPlatform.isDesktop()) {
      return false;
    }
    // we define that there is fix if there was an update at least 10 secs ago
    return positionDelta / 1000 < 10;
  }

  /// Method called on every position update from the location plugin.
  void onPositionUpdate(position) {
    lastPosition = position;
    notifyListeners();
  }
}

class FemSelectionState extends ChangeNotifier {
  late Farm _farm;
  Field? _field;
  SubField? _subField;
  FieldRow? _row;
  FieldPlant? _plant;
  Experiment? _experiment;

  Farm get farm => _farm;

  Field? get field => _field;

  SubField? get subfield => _subField;

  FieldRow? get row => _row;

  FieldPlant? get plant => _plant;

  Experiment? get experiment => _experiment;

  void onFarmSelection(Farm farm) {
    this._farm = farm;

    // reset other items
    this._field = null;
    this._subField = null;
    this._row = null;
    this._plant = null;
    notifyListeners();
  }

  void onFieldSelection(Field? field) {
    onFieldSelectionSilently(field);
    notifyListeners();
  }

  void onFieldSelectionSilently(Field? field) {
    this._field = field;

    // reset other items
    this._subField = null;
    this._row = null;
    this._plant = null;
  }

  void onSubFieldSelection(SubField? subField) {
    onSubFieldSelectionSilently(subField);
    notifyListeners();
  }

  void onSubFieldSelectionSilently(SubField? subField) {
    this._subField = subField;

    // reset other items
    this._row = null;
    this._plant = null;
  }

  void onRowSelection(FieldRow? row) {
    onRowSelectionSilently(row);
    notifyListeners();
  }

  void onRowSelectionSilently(FieldRow? row) {
    this._row = row;

    // reset other items
    this._plant = null;
  }

  void onPlantSelection(FieldPlant? plant) {
    onPlantSelectionSilently(plant);
    notifyListeners();
  }

  void onPlantSelectionSilently(FieldPlant? plant) {
    this._plant = plant;

    // reset other items
  }

  void onExperimentSelection(Experiment? experiment) {
    onExperimentSelectionSilently(experiment);
    notifyListeners();
  }

  void onExperimentSelectionSilently(Experiment? experiment) {
    this._experiment = experiment;
  }
}

class GenericReloader extends ChangeNotifier {
  void reload() {
    notifyListeners();
  }
}
