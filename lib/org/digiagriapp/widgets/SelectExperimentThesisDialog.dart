import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class ExperimentThesisSelectionDialog extends StatefulWidget {
  const ExperimentThesisSelectionDialog({
    super.key,
  });

  @override
  State<ExperimentThesisSelectionDialog> createState() =>
      _ExperimentThesisSelectionDialogState();
}

class _ExperimentThesisSelectionDialogState
    extends State<ExperimentThesisSelectionDialog> {
  Experiment? selectedExperiment;
  Thesis? selectedThesis;
  Map<String, Experiment>? experimentsMap;
  Map<String, Thesis>? thesisMap;

  Future<Map<String, Experiment>> getExperimentsMap(BuildContext context,
      FemApi? femApi, Map<String, dynamic> errorMap) async {
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    var experiments = await femApi!.getExperiments(selectionState.farm.id,
        fieldId: selectionState.field!.id,
        subfieldId: selectionState.subfield?.id,
        rowId: selectionState.row?.id,
        plantId: selectionState.plant?.id,
        error: errorMap);
    Map<String, Experiment> name2ExperimentMap =
        experiments.asMap().map((index, exp) => MapEntry(exp.name!, exp));
    return name2ExperimentMap;
  }

  Future<Map<String, Thesis>> getThesisMap(BuildContext context,
      int experimentId, FemApi? femApi, Map<String, dynamic> errorMap) async {
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    var thesis = await femApi!.getThesisExperiment(
        selectionState.farm.id, experimentId,
        error: errorMap);
    Map<String, Thesis> name2ThesisMap =
        thesis.asMap().map((index, th) => MapEntry(th.name!, th));
    return name2ThesisMap;
  }

  Future<Widget> getWidget(BuildContext context) async {
    if (experimentsMap == null) {
      FemApi? femApi =
          Provider.of<FemProjectState>(context, listen: false).getFemApi();
      Map<String, dynamic> errorMap = {};
      experimentsMap = await getExperimentsMap(context, femApi, errorMap);
    }

    return AlertDialog(
      title: SmashUI.titleText("Select"),
      content: SizedBox(
        // height: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SmashUI.titleText("Experiment"),
            const SizedBox(height: 8),
            DropdownButton<Experiment>(
              isExpanded: true,
              value: selectedExperiment,
              items: experimentsMap!.values.map((item) {
                return DropdownMenuItem(value: item, child: Text(item.name!));
              }).toList(),
              onChanged: (value) async {
                selectedExperiment = value;
                selectedThesis = null;
                thesisMap = null;
                if (value != null) {
                  FemApi? femApi =
                      Provider.of<FemProjectState>(context, listen: false)
                          .getFemApi();
                  Map<String, dynamic> errorMap = {};
                  var thesisMapFetched = await getThesisMap(
                      context, selectedExperiment!.id!, femApi, errorMap);
                  print(thesisMapFetched.length);
                  setState(() {
                    thesisMap = thesisMapFetched;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            if (thesisMap != null && thesisMap!.isNotEmpty)
              Column(
                children: [
                  SmashUI.titleText("Thesis"),
                  const SizedBox(height: 8),
                  DropdownButton<Thesis>(
                    isExpanded: true,
                    value: selectedThesis,
                    items: thesisMap!.values.map((item) {
                      return DropdownMenuItem(
                          value: item, child: Text(item.name!));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedThesis = value;
                      });
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(), // cancel
          child: const Text('Cancel'),
        ),
        if (selectedExperiment != null && selectedThesis != null)
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop([selectedExperiment, selectedThesis]);
            },
            child: const Text('Confirm'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.data == null) {
          return SmashCircularProgress();
        }

        Widget widget = projectSnap.data as Widget;
        return widget;
      },
      future: getWidget(context),
    );
  }
}
