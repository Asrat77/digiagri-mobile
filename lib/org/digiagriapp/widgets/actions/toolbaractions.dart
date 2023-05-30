import 'package:digiagriapp/org/digiagriapp/core/GenericFormView.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';

abstract class AbstractToolbarAction {
  /// Get the name of the action
  String getName();

  /// Get the action representing wiget.
  Widget getActionTitleWidget() {
    var name = getName();
    var icon = FemUI.FEM_ICONS[name];
    if (icon != null) {
      return Tooltip(
        message: name,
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
      return FemUI.getBottomBarText(name);
    }
  }

  /// Get the widget to place in the main view
  Widget getViewWidget(BuildContext context);

  /// Add a new object using the generic view for this type.
  void addNewAction(BuildContext context) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GenericFormView(getName(), -1),
        ));
  }
}
