import 'dart:convert';
import 'dart:io';

// Removed: api_connection import not used here
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/PlantsOnMapViewer.dart';
import 'package:csv/csv.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
// Removed direct flutter_map and latlong usage in favor of PlantsOnMapViewer
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class LabelFromFileAction extends StatefulWidget {
  const LabelFromFileAction({Key? key}) : super(key: key);

  @override
  LabelFromFileActionState createState() => LabelFromFileActionState();
}

class LabelFromFileActionState extends State<LabelFromFileAction> {
  late Future<List<Field>> fields;
  late Future<List<FieldPlant>> plants;
  late Future<List<FieldPole>> poles;
  late FemSelectionState selectionState;
  CenterableMap? fmap;
  JTS.Envelope? bounds;
  var subfield;

  PlatformFile? _selectedFile;
  List<Map<String, dynamic>>? _parsedCsvData;
  bool _isLoading = false;
  String? _errorMessage;

  FieldPlant? _selectedPlant;
  List<Map<String, dynamic>> _assignments = [];

  @override
  void initState() {
    super.initState();
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    selectionState = Provider.of<FemSelectionState>(context, listen: false);

    var femApi = projectState.getFemApi();
    fields = femApi!
        .getFields(selectionState.farm.id, fieldId: selectionState.field?.id);
    plants = femApi.getPlants(
      selectionState.farm.id,
      selectionState.field?.id,
      subfieldId: selectionState.subfield?.id,
    );
    poles = femApi.getPoles(
      selectionState.farm.id,
      fieldId: selectionState.field?.id,
      subfieldId: selectionState.subfield?.id,
    );
  }

  Future<void> _pickAndParseCsvFile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _parsedCsvData = null;
      _selectedFile = null;
    });
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.files.single.path != null) {
        _selectedFile = result.files.single;
        final path = _selectedFile!.path!;
        final input = File(path).openRead();
        final csvFields = await input
            .transform(utf8.decoder)
            .transform(CsvToListConverter(shouldParseNumbers: false, eol: '\n'))
            .toList();

        if (csvFields.isEmpty) {
          setState(() {
            _errorMessage = AppLocalizations.of(context)!.errorParsingCSVFile;
            _isLoading = false;
          });
          return;
        }

        List<String> header =
            csvFields[0].map((e) => e.toString().toLowerCase().trim()).toList();

        if (header.isNotEmpty && header[0].startsWith('\uFEFF')) {
          header[0] = header[0].substring(1);
        }

        const String labelCol = 'label';
        const String thesisCol = 'thesis';
        const String experimentCol = 'experiment';

        if (!header.contains(labelCol) ||
            !header.contains(thesisCol) ||
            !header.contains(experimentCol)) {
          setState(() {
            _errorMessage =
                "${AppLocalizations.of(context)!.invalidCSVFormat}. Required columns: '$labelCol', '$thesisCol', '$experimentCol'.";
            _isLoading = false;
          });
          return;
        }

        int labelIndex = header.indexOf(labelCol);
        int thesisIndex = header.indexOf(thesisCol);
        int experimentIndex = header.indexOf(experimentCol);

        List<Map<String, dynamic>> listData = [];
        for (int i = 1; i < csvFields.length; i++) {
          if (csvFields[i].length == header.length) {
            listData.add({
              'label': csvFields[i][labelIndex].toString(),
              'thesis': csvFields[i][thesisIndex].toString(),
              'experiment': csvFields[i][experimentIndex].toString(),
            });
          } else {
            print('Skipping CSV row ${i + 1} due to column count mismatch.');
          }
        }
        setState(() {
          _parsedCsvData = listData;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            "${AppLocalizations.of(context)!.errorParsingCSVFile}: $e";
        _isLoading = false;
      });
    }
  }

  Future<void> _handleProcessLabels() async {
    if (_parsedCsvData == null || _parsedCsvData!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.noDataToProcess)),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      setState(() {
        _errorMessage =
            AppLocalizations.of(context)!.unableToConnectToTheServer;
        _isLoading = false;
      });
      return;
    }

    // Check if field is selected
    if (selectionState.field == null) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)?.farmNotSelected ??
            "Field not selected";
        _isLoading = false;
      });
      return;
    }

    try {
      // Create a list of ThesisPlant objects from the assignments
      List<ThesisPlant> thesisPlants = [];

      for (var assignment in _assignments) {
        FieldPlant plant = assignment['plant'] as FieldPlant;
        Map<String, dynamic> csvItem =
            assignment['csvItem'] as Map<String, dynamic>;

        // Create a new ThesisPlant object
        ThesisPlant thesisPlant = ThesisPlant()
          ..label = csvItem['label']
          ..plant = plant.id
          ..plant_name = plant.getLabel()
          ..thesis_name = csvItem['thesis']
          ..experiment_name = csvItem['experiment']
          ..start_date = DateTime.now()
              .toIso8601String()
              .split('T')[0]; // Current date in YYYY-MM-DD format

        thesisPlants.add(thesisPlant);
      }

      if (thesisPlants.isEmpty) {
        setState(() {
          _errorMessage = AppLocalizations.of(context)!.noDataToProcess;
          _isLoading = false;
        });
        return;
      }

      // Convert the list to JSON
      List<Map<String, dynamic>> thesisPlantMaps =
          thesisPlants.map((tp) => tp.toMap()).toList();

      // Use the thesisPlant API endpoint
      await femApi.doPost(
          'api/1/farms/${selectionState.farm.id}/fields/${selectionState.field!.id}/thesisplants/',
          thesisPlantMaps);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              AppLocalizations.of(context)!.labelsAssignedSuccessfullyFromFile),
          backgroundColor: Colors.green,
        ),
      );

      // Clear assignments after successful upload
      setState(() {
        _assignments = [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            "${AppLocalizations.of(context)!.errorAssigningLabelsFromFile}: $e";
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.errorAssigningLabelsFromFile),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Removed styling based on assignments in map; assignments are shown in the panel

  Widget _buildControlsPanel(BuildContext context) {
    List<Map<String, dynamic>>? displayableCsvData =
        _parsedCsvData?.where((csvItem) {
      return !_assignments
          .any((assignment) => assignment['csvItem'] == csvItem);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElevatedButton.icon(
            icon: Icon(MdiIcons.fileUploadOutline),
            label: Text(AppLocalizations.of(context)!.uploadCSV),
            onPressed: _isLoading ? null : _pickAndParseCsvFile,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 40),
            ),
          ),
          SizedBox(height: 16),
          if (_isLoading && _selectedFile == null)
            Center(
                child: SmashCircularProgress(
                    label: AppLocalizations.of(context)!.parsingCSV)),
          if (_selectedFile != null) ...[
            Text(
                "${AppLocalizations.of(context)!.fileSelectedPrefix} ${_selectedFile!.name}"),
            SizedBox(height: 8),
            if (_parsedCsvData != null)
              Text(
                  "${_parsedCsvData!.length} ${AppLocalizations.of(context)!.rowsFoundInCSV}"),
          ],
          if (_errorMessage != null) ...[
            SizedBox(height: 8),
            Text(_errorMessage!, style: TextStyle(color: Colors.red)),
          ],
          if (displayableCsvData != null && displayableCsvData.isNotEmpty) ...[
            SizedBox(height: 16),
            Text("CSV Data Preview:",
                style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: 8),
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4.0)),
                child: ListView.separated(
                  itemCount: displayableCsvData.length,
                  separatorBuilder: (context, index) => Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = displayableCsvData[index];
                    return ListTile(
                      title: Text("Label: ${item['label']}"),
                      subtitle: Text(
                          "Thesis: ${item['thesis']} - Experiment: ${item['experiment']}"),
                      onTap: () {
                        if (_selectedPlant != null) {
                          setState(() {
                            _assignments.add({
                              'plant': _selectedPlant!,
                              'csvItem': item,
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      "Assigned '${item['label']}' to plant '${_selectedPlant!.getLabel()}'")),
                            );
                            _selectedPlant = null;
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(AppLocalizations.of(context)!
                                    .selectAPlantFirst)),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 16),
          ],
          if (_assignments.isNotEmpty) ...[
            Text("Assignments:",
                style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: 8),
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueGrey),
                    borderRadius: BorderRadius.circular(4.0)),
                child: ListView.separated(
                  itemCount: _assignments.length,
                  separatorBuilder: (context, index) => Divider(height: 1),
                  itemBuilder: (context, index) {
                    final assignment = _assignments[index];
                    final FieldPlant plant = assignment['plant'] as FieldPlant;
                    final Map<String, dynamic> csvItem =
                        assignment['csvItem'] as Map<String, dynamic>;
                    return ListTile(
                      title: Text("Plant: ${plant.getLabel()} (${plant.id})"),
                      subtitle: Text(
                          "Assigned: Label: ${csvItem['label']}, Thesis: ${csvItem['thesis']}, Experiment: ${csvItem['experiment']}"),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.redAccent),
                        tooltip: AppLocalizations.of(context)!.removeAssignment,
                        onPressed: () {
                          setState(() {
                            _assignments.removeAt(index);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(AppLocalizations.of(context)!
                                      .assignmentRemoved)),
                            );
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 16),
          ],
          if (_isLoading && _selectedFile != null)
            Center(
                child: SmashCircularProgress(
                    label:
                        AppLocalizations.of(context)!.processingLabelsMessage)),
        ],
      ),
    );
  }

  Future<Widget> _getFieldData(
      BuildContext context,
      FemProjectState projectState,
      Farm farm,
      Field infield,
      List<Field> fields,
      List<FieldPlant> allPlants,
      List<FieldPole> poles) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    Field field = fields.firstWhere((f) => f.id == infield.id);
    var geom = (selectionState.subfield != null)
        ? selectionState.subfield!.geom
        : field.geom;
    if (geom == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.couldNotLoadSubfieldGeometry);
    }
    List<double> wsen = geom.bbox!;

    // Initialize map
    final bool mapRotation = FemDefaultConfig.mapRotation;
    fmap = CenterableMap(key: UniqueKey());
    if (bounds != null) {
      fmap!.setInitParameters(
        maxZoom: 25,
        initBounds: bounds,
        canRotate: mapRotation,
      );
    } else {
      fmap!.setInitParameters(
        maxZoom: 25,
        initBounds: JTS.Envelope.fromCoordinates(
          JTS.Coordinate(wsen[0], wsen[1]),
          JTS.Coordinate(wsen[2], wsen[3]),
        ),
        canRotate: mapRotation,
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Stack(children: [
        Center(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(right: 5.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(5)),
                      border: Border.all(
                        color: FemColors.mainDecorations,
                        width: 2,
                      ),
                    ),
                    child: PlantsOnMapViewer(
                      fmap: fmap!,
                      femApi: femApi,
                      farm: farm,
                      field: field,
                      subfield: selectionState.subfield,
                      allPlants: true,
                      showRowSelector: false,
                      selectedPlantIds: _selectedPlant != null
                          ? {_selectedPlant!.id!}
                          : const {},
                      onPlantTap: (plant) {
                        if (fmap != null) {
                          bounds = fmap!.getBounds();
                        }
                        setState(() {
                          if (_selectedPlant?.id == plant.id) {
                            _selectedPlant = null;
                          } else {
                            _selectedPlant = plant;
                          }
                        });
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: _buildControlsPanel(context),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);

    // Check if a field is selected
    if (selectionState.field == null) {
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Icon(
                  MdiIcons.fileDocumentOutline,
                  color: FemColors.mainBackground,
                ),
              ),
              Expanded(
                  child:
                      Text(AppLocalizations.of(context)!.assignLabelFromFile)),
            ],
          ),
        ),
        body: Center(
          child: SmashUI.errorWidget(
            AppLocalizations.of(context)?.farmNotSelected ??
                "Please select a field first",
          ),
        ),
      );
    }

    return Scaffold(
        appBar: AppBar(
          title: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Icon(
                  MdiIcons.fileDocumentOutline,
                  color: FemColors.mainBackground,
                ),
              ),
              Expanded(
                  child:
                      Text(AppLocalizations.of(context)!.assignLabelFromFile)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: AppLocalizations.of(context)!.processLabels,
              onPressed: (_parsedCsvData != null &&
                      _parsedCsvData!.isNotEmpty &&
                      !_isLoading)
                  ? _handleProcessLabels
                  : null,
              icon: Icon(MdiIcons.checkAll),
            ),
          ],
        ),
        body: FutureBuilder<List>(
          future: Future.wait([fields, plants, poles]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return SmashCircularProgress(
                  label: AppLocalizations.of(context)!.loadingData);
            }
            if (snapshot.hasError) {
              return SmashUI.errorWidget(snapshot.error.toString());
            }

            List<Field> fetchedFields = snapshot.data![0] as List<Field>;
            List<FieldPlant> fetchedPlants =
                snapshot.data![1] as List<FieldPlant>;
            List<FieldPole> fetchedPoles = snapshot.data![2] as List<FieldPole>;

            // We already checked selectionState.field != null earlier, so this assertion is safe
            return FutureBuilder<Widget>(
              future: _getFieldData(
                  context,
                  projectState,
                  selectionState.farm,
                  selectionState
                      .field!, // This is safe because we checked earlier
                  fetchedFields,
                  fetchedPlants,
                  fetchedPoles),
              builder: (context, widgetSnapshot) {
                if (widgetSnapshot.connectionState == ConnectionState.waiting) {
                  return SmashCircularProgress(
                      label: AppLocalizations.of(context)!.loadingMap);
                }
                if (widgetSnapshot.hasError) {
                  return SmashUI.errorWidget(widgetSnapshot.error.toString());
                }
                if (!widgetSnapshot.hasData) {
                  return SmashUI.errorWidget(
                      AppLocalizations.of(context)!.errorBuildingView);
                }
                return widgetSnapshot.data!;
              },
            );
          },
        ));
  }
}
