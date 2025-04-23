import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:smashlibs/smashlibs.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CenterableMap extends SmashMapWidget {
  final bool showCenterButton;

  CenterableMap({Key? key, this.showCenterButton = true}) : super(key: key);

  @override
  Widget consumeBuild(SmashMapBuilder mapBuilder) {
    Widget mapWidget = super.consumeBuild(mapBuilder);

    if (!showCenterButton) {
      return mapWidget;
    }

    return Stack(
      children: [
        mapWidget,
        Positioned(
          right: 16.0,
          bottom: 16.0,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: Colors.white,
            onPressed: () => _centerOnUserLocation(mapBuilder.context!),
            child: Icon(
              MdiIcons.crosshairsGps,
              color: SmashColors.mainDecorations,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _centerOnUserLocation(BuildContext context) async {
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppLocalizations.of(context)!.locationServicesDisabled)),
      );

      await Geolocator.openLocationSettings();

      return;
    }

    // Check location permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      print(permission == LocationPermission.denied);

      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.locationPermissionsDenied)),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!
                .locationPermissionsPermanentlyDenied)),
      );
      return;
    }

    try {
      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Center the map on the user's location
      centerOn(JTS.Coordinate(position.longitude, position.latitude));

      // Optional: Zoom to a closer level if needed
      // zoomTo(16.0);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                '${AppLocalizations.of(context)?.couldNotGetCurrentLocation}: $e')),
      );
    }
  }
}
