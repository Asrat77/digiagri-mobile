import 'package:DigiAgriApp/main.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/DataFunctions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/RowPage.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/PlantPage.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/SubfieldPage.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class GenericListViewAction extends AbstractToolbarAction {
  String _type;
  late bool multiSelect;
  GenericListViewAction(
    this._type,
    this.multiSelect,
  );

  @override
  String getName() {
    return _type;
  }

  @override
  bool canAddNew() {
    return true;
  }

  @override
  Widget getViewWidget(BuildContext context) {
    return Consumer<GenericReloader>(builder: (context, provObject, child) {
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
    if (!(dataObj is List)) {
      // TODO check this workaround (should be solved differently)
      FemSelectionState selectionState =
          Provider.of<FemSelectionState>(context, listen: false);
      if (_type == "Row") {
        selectionState.onRowSelectionSilently(null);
      }
      dataObj = await dataFunction(context);
      if (dataObj is Widget) {
        return dataObj;
      }
    }
    List<SerializableObj> dataList = dataObj;

    // get all rows for the field
    if (dataList.isNotEmpty) {
      List<Widget> rowsWidgets = [];
      for (var dataItem in dataList) {
        var map = dataItem.toMap();

        var rowId =
            GenericListRow(map['id']!, dataItem.getLabel(), _type, multiSelect);
        rowsWidgets.add(rowId);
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
      return Center(
          child:
              SmashUI.titleText(AppLocalizations.of(context)!.noDataAvailable));
    }
  }
}

class GenericListRow extends StatefulWidget {
  final int thisId;
  final String thisLabel;
  final String ffn;
  final bool multiSelect;
  GenericListRow(this.thisId, this.thisLabel, this.ffn, this.multiSelect,
      {Key? key})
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
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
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
                  child: GenericFormView(
                    FemFormNames.FIELDS_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
      selectionState.onFieldSelectionSilently(null);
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
                  child: GenericFormView(
                    FemFormNames.SUBFIELD_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
      selectionState.onSubFieldSelectionSilently(null);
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
                  child: GenericFormView(
                    FemFormNames.ROWS_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
      selectionState.onRowSelectionSilently(null);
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
                  child: GenericFormView(
                    FemFormNames.PLANTS_LIST,
                    widget.thisId,
                    doScaffold: false,
                  ),
                  height: 300)));
      selectionState.onPlantSelectionSilently(null);
    } else {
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

    var checkBox = IconButton(
        iconSize: imagesWidth / 2.0,
        color: FemColors.mainDecorations,
        onPressed: () async {
          context.read<SelectedRowsNotifier>().setSelectedRows(context
                  .read<SelectedRowsNotifier>()
                  .selectedRows
                  .contains(thisId)
              ? context
                  .read<SelectedRowsNotifier>()
                  .selectedRows
                  .where(
                    (element) => element != thisId,
                  )
                  .toList()
              : [...context.read<SelectedRowsNotifier>().selectedRows, thisId]);
        },
        icon: Icon(
            context.watch<SelectedRowsNotifier>().selectedRows.contains(thisId)
                ? MdiIcons.checkboxMarkedOutline
                : MdiIcons.checkboxBlankOutline));
    var selectionButton = IconButton(
        iconSize: imagesWidth / 2.0,
        color: FemColors.mainDecorations,
        onPressed: () async {
          var view = await getViewForType();
          if (view != null) {
            await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => view,
                ));
            // if (mounted) setState(() {});
          } else {
            SmashDialogs.showWarningDialog(context,
                "${AppLocalizations.of(context)!.unableToLoadViewFor} ${widget.thisLabel}");
          }
        },
        icon: Icon(MdiIcons.play));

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
            if (widget.multiSelect) checkBox,
            exp_widget,
            selectionButton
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

  Future<Widget?> getViewForType() async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    if (ffn == "SubField") {
      List<SubField> subFields = await femApi.getSubfield(
          selectionState.farm.id, selectionState.field?.id,
          subfieldId: thisId);
      if (subFields.length != 1) {
        return null;
      }
      selectionState.onSubFieldSelection(subFields[0]);
      return SubfieldPage();
    } else if (ffn == "Row") {
      List<FieldRow> rows = await femApi.getRows(
          selectionState.farm.id, selectionState.field?.id,
          subfieldId: selectionState.subfield?.id, rowId: thisId);
      if (rows.length != 1) {
        return null;
      }
      selectionState.onRowSelection(rows[0]);
      return RowPage();
    } else if (ffn == "Plant") {
      List<FieldPlant> plants = await femApi.getPlants(
          selectionState.farm.id, selectionState.field!.id,
          subfieldId: selectionState.subfield?.id,
          rowId: selectionState.row?.id,
          plantId: thisId);
      if (plants.length != 1) {
        return null;
      }
      selectionState.onPlantSelection(plants[0]);
      return PlantPage();
    } else {
      return GenericFormView(ffn, thisId);
    }
  }
}
