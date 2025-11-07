import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/PlantNavigationUtils.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

class PlantNavigationControls extends StatefulWidget {
  final int selectedPlantId;
  final List<FieldPlant> plants;
  final List<FieldRow> rows;
  final String navigationMode;
  final ValueChanged<int?> onPlantSelected;
  final ValueChanged<String> onNavigationModeChanged;

  const PlantNavigationControls({
    Key? key,
    required this.selectedPlantId,
    required this.plants,
    required this.rows,
    required this.navigationMode,
    required this.onPlantSelected,
    required this.onNavigationModeChanged,
  }) : super(key: key);

  @override
  _PlantNavigationControlsState createState() =>
      _PlantNavigationControlsState();
}

class _PlantNavigationControlsState extends State<PlantNavigationControls> {
  late String _currentNavigationMode;

  @override
  void initState() {
    super.initState();
    _currentNavigationMode = widget.navigationMode;
  }

  @override
  void didUpdateWidget(covariant PlantNavigationControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.navigationMode != oldWidget.navigationMode) {
      _currentNavigationMode = widget.navigationMode;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter plants based on navigation mode
    final List<FieldPlant> navigablePlants;
    if (_currentNavigationMode == 'named') {
      navigablePlants = widget.plants
          .where((p) => p.getLabel().isNotEmpty)
          .toList();
    } else {
      navigablePlants = widget.plants;
    }

    // Find adjacent plants within the filtered list
    final prevId = findAdjacentPlantId(
      widget.selectedPlantId,
      navigablePlants,
      widget.rows,
      false,
    );
    final nextId = findAdjacentPlantId(
      widget.selectedPlantId,
      navigablePlants,
      widget.rows,
      true,
    );

    // Define navigation options dynamically using translations
    final List<Map<String, String>> navigationOptions = [
      {
        'value': 'all',
        'label': AppLocalizations.of(context)!.navigationAllPlants,
      },
      {
        'value': 'named',
        'label': AppLocalizations.of(context)!.navigationNamedPlants,
      },
    ];

    // Check if we should use desktop layout (large screen)
    final _isLargeScreen = !ScreenUtilities.isLargeScreen(context);

    // Create the navigation arrows
    final previousButton = FloatingActionButton(
      heroTag: "prevPlantBtn_widget",
      mini: true,
      backgroundColor: prevId != null
          ? Color.alphaBlend(
              Theme.of(context).colorScheme.primary.withAlpha(112),
              Colors.white,
            )
          : Colors.grey,
      onPressed: prevId != null ? () => widget.onPlantSelected(prevId) : null,
      child: Icon(Icons.arrow_back, color: Colors.black),
    );

    final nextButton = FloatingActionButton(
      heroTag: "nextPlantBtn_widget",
      mini: true,
      backgroundColor: nextId != null
          ? Color.alphaBlend(
              Theme.of(context).colorScheme.primary.withAlpha(112),
              Colors.white,
            )
          : Colors.grey,
      onPressed: nextId != null ? () => widget.onPlantSelected(nextId) : null,
      child: Icon(Icons.arrow_forward, color: Colors.black),
    );

    // Create the dropdown
    final dropdown = Container(
      decoration: BoxDecoration(
        border: Border.all(color: FemColors.mainDecorationsDarker, width: 1),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: DropdownButton<String>(
        value: _currentNavigationMode,
        onChanged: (String? newValue) {
          if (newValue != null) {
            setState(() {
              _currentNavigationMode = newValue;
            });
            widget.onNavigationModeChanged(newValue);
          }
        },
        items: navigationOptions.map<DropdownMenuItem<String>>((
          Map<String, String> option,
        ) {
          return DropdownMenuItem<String>(
            value: option['value'],
            child: Text(option['label']!),
          );
        }).toList(),
      ),
    );

    if (!_isLargeScreen) {
      // Desktop layout: all in one row
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          previousButton,
          SizedBox(width: 10),
          dropdown,
          SizedBox(width: 10),
          nextButton,
        ],
      );
    } else {
      // Mobile layout: arrows and dropdown on separate rows
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // First row: navigation arrows
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [previousButton, SizedBox(width: 20), nextButton],
          ),
          SizedBox(height: 8),
          // Second row: dropdown
          dropdown,
        ],
      );
    }
  }
}
