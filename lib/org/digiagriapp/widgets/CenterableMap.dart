import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:smashlibs/smashlibs.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';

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
  List<String>? _rowIds;
  List<String>? selectedRows;
  ValueChanged<List<String>>? _onRowChanged;
  bool _multiSelect = false;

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

  void setRowSelectorData(ValueChanged<List<String>>? onRowChanged,
      List<String> rowIds, List<String> selectedRows, bool multiSelect) {
    _rowIds = rowIds;
    _onRowChanged = onRowChanged;
    _multiSelect = multiSelect;
    this.selectedRows = selectedRows;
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

    if (_rowIds != null && _rowIds!.isNotEmpty) {
      stackChildren.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0, right: 16.0),
          child: Align(
            alignment: Alignment.bottomRight,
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
              child: _multiSelect
                  ? TextButton.icon(
                      onPressed: () async {
                        var resp =
                            await SmashDialogs.showMultiSelectionComboDialog(
                                mapBuilder.context!,
                                AppLocalizations.of(mapBuilder.context!)!
                                    .selectRows,
                                _rowIds!,
                                selectedItems: selectedRows ?? []);
                        if (resp != null) {
                          selectedRows = resp;
                          if (_onRowChanged != null) {
                            _onRowChanged!(selectedRows!);
                          }
                        }
                      },
                      label: Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Text(
                            AppLocalizations.of(mapBuilder.context!)!
                                .selectRows,
                            style: TextStyle(
                                color: SmashColors.mainDecorations,
                                fontSize: 14)),
                      ),
                      icon: Icon(MdiIcons.landRowsHorizontal,
                          color: SmashColors.mainDecorations, size: 20),
                    )
                  : DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isDense: true,
                        value: selectedRows != null ? selectedRows![0] : "",
                        items: _rowIds!.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: value == ""
                                ? Text(
                                    AppLocalizations.of(mapBuilder.context!)!
                                        .allRows,
                                    style: TextStyle(
                                        color: SmashColors.mainDecorations,
                                        fontSize: 14))
                                : Text(
                                    AppLocalizations.of(mapBuilder.context!)!
                                        .selectedRow(value),
                                    style: TextStyle(
                                        color: SmashColors.mainDecorations,
                                        fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            selectedRows = [newValue];
                            if (_onRowChanged != null) {
                              _onRowChanged!([newValue]);
                            }
                          }
                        },
                        icon: Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Icon(MdiIcons.landRowsHorizontal,
                              color: SmashColors.mainDecorations, size: 20),
                        ),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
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
