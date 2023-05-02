import 'package:flutter/material.dart';

abstract class AbstractToolbarAction {
  /// Get the action name.
  String getActionName();

  /// Get the widget to place in the main view
  Widget getViewWidget(BuildContext context);
}
