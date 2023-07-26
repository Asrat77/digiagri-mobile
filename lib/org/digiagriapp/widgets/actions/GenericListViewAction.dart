import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/DataFunctions.dart';
import 'package:digiagriapp/org/digiagriapp/core/GenericMapFormView.dart';
import 'package:digiagriapp/org/digiagriapp/core/GenericFormView.dart';
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class GenericListViewAction extends AbstractToolbarAction {
  String _type;
  GenericListViewAction(this._type);

  @override
  String getName() {
    return _type;
  }

  @override
  Widget getViewWidget(BuildContext context) {
    return Consumer<FemGenericListHandler>(
        builder: (context, provObject, child) {
      return FutureBuilder(
        builder: (context, projectSnap) {
          if (projectSnap.hasError) {
            return SmashUI.errorWidget(projectSnap.error.toString());
          } else if (projectSnap.connectionState == ConnectionState.none ||
              projectSnap.data == null) {
            return SmashCircularProgress(label: "Loading data...");
          }

          Widget widget = projectSnap.data! as Widget;

          return widget;
        },
        future: _getListItems(
          context,
        ),
      );
    });
  }

  /// Get the data from the server and generate
  /// all widgets from these.
  Future<Widget> _getListItems(
    BuildContext context,
  ) async {
    var dataFunction = DataFunctions.DATA_RETRIEVER_FUNCTION[_type];
    if (dataFunction == null) {
      return SmashUI.errorWidget("No datafunction available for type: $_type.");
    }

    var dataObj = await dataFunction(context);
    if (dataObj is Widget) {
      return dataObj;
    }
    List<SerializableObj> dataList = dataObj;

    // get all rows for the field
    if (dataList.isNotEmpty) {
      List<Widget> rowsWidgets = [];
      for (var dataItem in dataList) {
        var map = dataItem.toMap();
        var rowwid = GenericListRow(map['id']!, dataItem.getLabel(), _type);
        rowsWidgets.add(rowwid);
      }

      return SingleChildScrollView(
        key: UniqueKey(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: rowsWidgets,
        ),
      );
    } else {
      return Center(child: SmashUI.titleText("No data available."));
    }
  }
}

class GenericListRow extends StatefulWidget {
  final int thisId;
  final String thisLabel;
  final String ffn;
  const GenericListRow(this.thisId, this.thisLabel, this.ffn, {Key? key})
      : super(key: key);

  @override
  State<GenericListRow> createState() => _GenericListRowState();
}

class _GenericListRowState extends State<GenericListRow> {
  List<Widget> statsWidgets = [];
  late bool _isLargeScreen;
  late double _screenWidth;
  late int thisId;
  late String thisLabel;
  late String ffn;
  late Widget exp_widget;
  late IconButton icon;

  @override
  void initState() {
    super.initState();
    thisId = widget.thisId;
    thisLabel = widget.thisLabel;
    ffn = widget.ffn;
  }

  @override
  Widget build(BuildContext context) {
    _screenWidth = ScreenUtilities.getWidth(context);
    _isLargeScreen = ScreenUtilities.isLargeScreen(context);
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
    bool geometries = true;
    if (ffn == "Field") {
      exp_widget = Expanded(
          flex: 3,
          child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              title: SmashUI.titleText(thisLabel,
                  bold: true,
                  color: FemColors.mainDecorations,
                  textAlign: TextAlign.center),
              subtitle: SizedBox(
                  child: GenericMapFormView(
                    FemFormNames.FIELDS_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
    } else if (ffn == "SubField") {
      exp_widget = Expanded(
          flex: 3,
          child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              title: SmashUI.titleText(thisLabel,
                  bold: true,
                  color: FemColors.mainDecorations,
                  textAlign: TextAlign.center),
              subtitle: SizedBox(
                  child: GenericMapFormView(
                    FemFormNames.SUBFIELD_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
    } else if (ffn == "Row") {
      exp_widget = Expanded(
          flex: 3,
          child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              title: SmashUI.titleText(thisLabel,
                  bold: true,
                  color: FemColors.mainDecorations,
                  textAlign: TextAlign.center),
              subtitle: SizedBox(
                  child: GenericMapFormView(
                    FemFormNames.ROWS_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
    } else if (ffn == "Plant") {
      exp_widget = Expanded(
          flex: 3,
          child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              title: SmashUI.titleText(thisLabel,
                  bold: true,
                  color: FemColors.mainDecorations,
                  textAlign: TextAlign.center),
              subtitle: SizedBox(
                  child: GenericMapFormView(
                    FemFormNames.PLANTS_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
    } else {
      geometries = false;
      exp_widget = Expanded(
        flex: 3,
        child: ListTile(
          contentPadding: const EdgeInsets.all(15),
          title: SmashUI.titleText(thisLabel,
              bold: true,
              color: FemColors.mainDecorations,
              textAlign: TextAlign.center),
          // subtitle: Column(
          //     crossAxisAlignment: CrossAxisAlignment.center,
          //     children: [
          //       SmashUI.normalText(),
          //     ])
        ),
      );
    }
    if (geometries == true) {
      icon = IconButton(
          iconSize: imagesWidth / 2.0,
          color: FemColors.mainDecorations,
          onPressed: () async {
            Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericMapFormView(ffn, thisId),
                ));
          },
          icon: const Icon(MdiIcons.play));
    } else {
      icon = IconButton(
          iconSize: imagesWidth / 2.0,
          color: FemColors.mainDecorations,
          onPressed: () async {
            Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GenericFormView(ffn, thisId),
                ));
          },
          icon: const Icon(MdiIcons.play));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Container(
        decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(
          width: 2,
          color: FemColors.mainDecorations,
        ))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            exp_widget,
            icon
            // if (_isLargeScreen)
            //   if (statsWidgets.isNotEmpty)
            //     Expanded(
            //       flex: 3,
            //       child: ListTile(
            //         contentPadding: const EdgeInsets.all(15),
            //         title: SmashUI.titleText("Statistics",
            //             bold: true,
            //             color: FemColors.mainDecorations,
            //             textAlign: TextAlign.center),
            //         subtitle: Column(
            //           crossAxisAlignment: CrossAxisAlignment.center,
            //           children: statsWidgets,
            //         ),
            //       ),
            //     ),
          ],
        ),
      ),
    );
  }
}
