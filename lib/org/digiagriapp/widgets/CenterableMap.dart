import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:smashlibs/smashlibs.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CenterableMap extends SmashMapWidget {
  final bool showCenterButton;

  List<String>? _coloringOptions;
  String? _selectedColoringCriteria;
  ValueChanged<String?>? _onColoringCriteriaChanged;
  String? _colorByText;
  String? _clickToOpenText;
  // New members for legend visibility
  bool? _currentLegendVisibility;
  VoidCallback? _onToggleLegend;

  CenterableMap({Key? key, this.showCenterButton = true}) : super(key: key);

  void setExternalControls({
    List<String>? coloringOptions,
    String? selectedColoringCriteria,
    ValueChanged<String?>? onColoringCriteriaChanged,
    String? colorByText,
    String? clickToOpenText,
    bool? currentLegendVisibility,
    VoidCallback? onToggleLegend,
  }) {
    _coloringOptions = coloringOptions;
    _selectedColoringCriteria = selectedColoringCriteria;
    _onColoringCriteriaChanged = onColoringCriteriaChanged;
    _colorByText = colorByText;
    _clickToOpenText = clickToOpenText;
    _currentLegendVisibility = currentLegendVisibility;
    _onToggleLegend = onToggleLegend;
  }

  @override
  Widget consumeBuild(SmashMapBuilder mapBuilder) {
    Widget mapWidget = super.consumeBuild(mapBuilder);

    List<Widget> stackChildren = [mapWidget];
    double currentLeftOffset = 16.0;

    if (showCenterButton) {
      stackChildren.add(
        Positioned(
          left: currentLeftOffset,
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
      );
      currentLeftOffset += 40.0 + 16.0;
    }

    bool showColoringRelatedControls = _coloringOptions != null &&
        _onColoringCriteriaChanged != null &&
        _selectedColoringCriteria != null;

    bool shouldShowLegendToggleButton = _onToggleLegend != null &&
        _selectedColoringCriteria != null &&
        _selectedColoringCriteria != "None";

    if (showColoringRelatedControls) {
      if (shouldShowLegendToggleButton) {
        stackChildren.add(
          Positioned(
            left: currentLeftOffset,
            bottom: 16.0,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: _onToggleLegend,
              child: Icon(
                MdiIcons.mapLegend,
                color: SmashColors.mainDecorations,
              ),
            ),
          ),
        );
        currentLeftOffset += 40.0 + 16.0;
      }

      stackChildren.add(
        Positioned(
          left: currentLeftOffset,
          bottom: 16.0,
          child: Container(
            height: 40.0,
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4.0,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isDense: true,
                value: _selectedColoringCriteria,
                items: _coloringOptions!.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value,
                        style: TextStyle(
                            color: SmashColors.mainDecorations, fontSize: 14)),
                  );
                }).toList(),
                onChanged: _onColoringCriteriaChanged,
                icon: Icon(MdiIcons.palette,
                    color: SmashColors.mainDecorations, size: 20),
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(children: stackChildren);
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
