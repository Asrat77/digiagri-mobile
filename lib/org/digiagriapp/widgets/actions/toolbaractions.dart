import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/functions.dart';

abstract class AbstractToolbarAction {
  /// Get the name of the action
  String getName(BuildContext context);
  String getFemTabName();

  /// signals if the current action needs an add button on top.
  bool canAddNew();

  /// Get the action representing wiget.
  Widget getActionTitleWidget(BuildContext context) {
    var femTabName = getFemTabName();
    var icon = FEM_ICONS[femTabName];

    var uiName = getFemTabNames(context)[femTabName];
    if (icon != null) {
      return Tooltip(
        message: uiName,
        child: Icon(
          icon,
          size: 38,
          color: FemColors.mainBackground,
        ),
      );
    } else {
      return FemUI.getBottomBarText(uiName ?? "");
    }
  }

  /// Get the widget to place in the main view
  Widget getViewWidget(BuildContext context);

  /// Add a new object using the generic view for this type.
  Future<void> addNewAction(BuildContext context) async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    var initialData = <String, dynamic>{};

    var femApi = projectState.getFemApi();
    var users = await femApi?.getUsers(selectionState.farm.id);
    var this_user = await GpPreferences().getString('username');
    var user = users!.firstWhere((user) => user.username == this_user).id;

    var femTabName = getFemTabName();
    dynamic selectedType = null;
    List<FormItemTypeConverter>? converters;
    if (femTabName == FemFormNames.MEASURE) {
      var errorMap = <String, dynamic>{};
      var femApi = projectState.getFemApi();
      var measureTypes = await femApi!.getMeasureTypes(error: errorMap);

      Map<String, MeasureType> name2TypeMap = measureTypes!
          .asMap()
          .map((index, type) => MapEntry(type.name!, type));
      List<String> items = name2TypeMap.keys.toList();
      var selected = await SmashDialogs.showSingleChoiceDialog(
          context, "Select measuretype", items);
      if (selected != null) {
        selectedType = name2TypeMap[selected];
        converters = getFormItemTypeConvertersMeasures();
        initialData["valuetype"] = selectedType.id;
      }
    }

    List<String> excludeKeys = [];
    if (selectionState.row == null) {
      excludeKeys.add("plant");
    } else {
      initialData["row"] = selectionState.row!.id;
    }
    if (selectionState.subfield == null) {
      excludeKeys.add("row");
    } else {
      initialData["subfield"] = selectionState.subfield!.id;
    }
    if (selectionState.field == null) {
      excludeKeys.add("subfield");
    } else {
      initialData["field"] = selectionState.field!.id;
    }
    if (selectionState.plant != null) {
      initialData["plant"] = selectionState.plant!.id;
    }
    if (selectionState.experiment != null) {
      initialData["experiment"] = selectionState.experiment!.id;
    }
    var timeformatter = DateFormat('yyyy-MM-dd HH:mm');
    var dateformatter = DateFormat('yyyy-MM-dd');
    initialData["farm"] = selectionState.farm.id;
    initialData["time"] = timeformatter.format(DateTime.now());
    initialData["start_date"] = dateformatter.format(DateTime.now());
    initialData["date"] = dateformatter.format(DateTime.now());
    initialData["observer"] = user;
    initialData["user"] = user;
    initialData["integrity"] = "true";

    await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GenericFormView(
            getFemTabName(),
            -1,
            canEdit: true,
            excludeKeys: excludeKeys,
            initialData: initialData,
            formItemTypeConverters: converters,
          ),
        ));
    GenericReloader provider =
        Provider.of<GenericReloader>(context, listen: false);
    provider.reload();
  }
}
