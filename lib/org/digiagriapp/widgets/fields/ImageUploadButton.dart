import 'dart:convert';
import 'package:dart_hydrologis_utils/dart_hydrologis_utils.dart'
    hide TextStyle;
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/settings.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:geoimage/geoimage.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';

class ImageUploadButton extends StatefulWidget {
  final Field field;
  final int farmId;
  final FieldPlant? plant;
  const ImageUploadButton(
    this.farmId,
    this.field,
    this.plant, {
    Key? key,
  }) : super(key: key);

  @override
  State<ImageUploadButton> createState() => _ImageUploadButtonState();
}

class _ImageUploadButtonState extends State<ImageUploadButton> {
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();

    if (!_isUploading) {
      return FloatingActionButton(
        tooltip: AppLocalizations.of(context)!.uploadNewImage,
        onPressed: () async {
          _isUploading = true;
          setState(() {});
          if (isDesktop()) {
            _isUploading = false;
            await SmashDialogs.showWarningDialog(
                context,
                AppLocalizations.of(context)!
                    .itIsNotYetPossibleToUploadImagesFromDesktop);
            return;
          }

          var defaultBand = await GpPreferences()
              .getString(FemApi.FEMAPI_KEY_REMOTEBAND_SELECTED, null);
          var defaultSensor = await GpPreferences()
              .getString(FemApi.FEMAPI_KEY_REMOTESENSOR_SELECTED, null);

          if (defaultSensor == null) {
            _isUploading = false;
            if (mounted) {
              await showWarningDialogPage(
                  context, AppLocalizations.of(context)!.pleaseSetTheBandBata,
                  page: const VisualizationSettings());
            }
            return;
          }
          var band = RemoteBandData().populateFromMap(jsonDecode(defaultBand!));
          var sensor =
              RemoteBandData().populateFromMap(jsonDecode(defaultSensor!));

          var imagePath = await Camera.loadImageFromGallery();
          if (imagePath != null) {
            var imageBytes = ImageUtilities.bytesFromImageFile(imagePath);

            var ts = TimeUtilities.ISO8601_TS_FORMATTER.format(DateTime.now());
            var dataMap = {
              'band_id': band.id,
              'sensor_id': sensor.id,
              'time': ts,
              'image': base64Encode(imageBytes),
            };
            if (widget.plant != null) {
              dataMap['plant_id'] = widget.plant!.id!;
            } else {
              dataMap['field_id'] = widget.field.id!;
            }
            try {
              if (widget.plant != null) {
                await femApi!
                    .postPlantImage(dataMap, widget.farmId, widget.field.id,
                        widget.plant!.id)
                    .then((response) {
                  if (response.statusCode == 200 ||
                      response.statusCode == 201) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)!
                              .imageSuccessfullyUploaded,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(AppLocalizations.of(context)!.anErrorOccurred),
                        backgroundColor: Colors.red,
                      ),
                    );
                    SmashDialogs.showToast(
                      context,
                      AppLocalizations.of(context)!.anErrorOccurred,
                    );
                  }
                });
              } else {
                await femApi!
                    .postFieldImage(dataMap, widget.farmId, widget.field.id)
                    .then((response) {
                  if (response.statusCode == 200 ||
                      response.statusCode == 201) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)!
                              .imageSuccessfullyUploaded,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(AppLocalizations.of(context)!.anErrorOccurred),
                        backgroundColor: Colors.red,
                      ),
                    );
                    SmashDialogs.showToast(
                      context,
                      AppLocalizations.of(context)!.anErrorOccurred,
                    );
                  }
                });
              }
              _isUploading = false;
            } catch (e) {
              if (!mounted) return;
              await SmashDialogs.showErrorDialog(context,
                  AppLocalizations.of(context)!.couldNotUploadPictureToServer);
              _isUploading = false;
            }
          } else {
            _isUploading = false;
            if (!mounted) return;
            await SmashDialogs.showWarningDialog(context,
                AppLocalizations.of(context)!.couldNotTakePictureFromGallery);
          }
          setState(() {});
        },
        child: Icon(
          MdiIcons.upload,
          color: FemColors.mainBackground,
          size: 36,
        ),
      );
    } else {
      return const Center(
        child: CircularProgressIndicator(
          backgroundColor: Colors.white,
          color: Colors.red,
        ),
      );
    }
  }

  Future<RemoteSensor?> getSensor(FemApi? femApi) async {
    // check if the current sensor is available on the server
    String? remoteSensorJson =
        await GpPreferences().getString(FemApi.FEMAPI_KEY_REMOTESENSOR, null);
    List<RemoteSensor> remoteSensorList = [];
    if (remoteSensorJson != null) {
      List<dynamic> remoteSensorMapsList = jsonDecode(remoteSensorJson);
      remoteSensorList = remoteSensorMapsList
          .map((e) => RemoteSensor().populateFromMap(e))
          .toList();
    }
    var deviceInfo = Device();
    var deviceId = await deviceInfo.getDeviceId();
    RemoteSensor? selectedRemoteSensor;
    if (remoteSensorList.length == 1) {
      // ! TODO Luca, check if this is ok
      selectedRemoteSensor = remoteSensorList.first;
    } else if (remoteSensorList.isNotEmpty) {
      selectedRemoteSensor =
          remoteSensorList.firstWhere((rs) => rs.uid == deviceId);
    }
    if (selectedRemoteSensor == null) {
      var model = await deviceInfo.getModel();
      var name = await deviceInfo.getName();
      var data = {
        // "id": 4,
        "name": model,
        "description": name,
        "uid": deviceId,
        "url": null,
        "farm": widget.farmId
      };
      Map<String, dynamic> error = {};

      try {
        await femApi!.postSensor(data, widget.farmId, error: error);
      } catch (e) {}
      remoteSensorList = await femApi!.getRemoteSensors();
      if (remoteSensorList.isNotEmpty) {
        var rmList = remoteSensorList.map((rm) => rm.toMap()).toList();
        String jsonString = jsonEncode(rmList);
        await GpPreferences()
            .setString(FemApi.FEMAPI_KEY_REMOTESENSOR, jsonString);
        if (remoteSensorList.isNotEmpty) {
          selectedRemoteSensor =
              remoteSensorList.firstWhere((rs) => rs.uid == deviceId);
        }
      }
      setState(() {});
    }
    return selectedRemoteSensor;
  }
}
