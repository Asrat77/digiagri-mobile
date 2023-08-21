import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract class AbstractToolbarAction {
  /// Get the name of the action
  String getName();

  /// signals if the current action needs an add button on top.
  bool canAddNew();

  /// Get the action representing wiget.
  Widget getActionTitleWidget() {
    var name = getName();
    var icon = FEM_ICONS[name];

    var uiName = FEM_TABNAMES[name];
    if (icon != null) {
      return Tooltip(
        message: uiName,
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Icon(
            icon,
            size: 46,
            color: FemColors.mainBackground,
          ),
        ),
      );
    } else {
      return FemUI.getBottomBarText(uiName);
    }
  }

  /// Get the widget to place in the main view
  Widget getViewWidget(BuildContext context);

  /// Add a new object using the generic view for this type.
  Future<void> addNewAction(BuildContext context) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GenericFormView(getName(), -1, canEdit: true),
        ));
    GenericReloader provider =
        Provider.of<GenericReloader>(context, listen: false);
    provider.reload();
  }
}
