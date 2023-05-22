import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/FieldPage.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:smashlibs/smashlibs.dart';

class MachinesViewAction extends AbstractToolbarAction {
  @override
  String getActionName() {
    return "Machinery";
  }

  @override
  Widget getViewWidget(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    return Center(
        child:
            SmashUI.titleText("TODO", bold: true, textAlign: TextAlign.center));
  }
}

class GenericEditingViewWidget extends StatefulWidget {
  String _name;
  GenericEditingViewWidget(this._name, {Key? key}) : super(key: key);

  @override
  State<GenericEditingViewWidget> createState() =>
      _GenericEditingViewWidgetState(_name);
}

class _GenericEditingViewWidgetState extends State<GenericEditingViewWidget> {
  String _name;
  _GenericEditingViewWidgetState(this._name);

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
