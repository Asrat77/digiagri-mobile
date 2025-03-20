import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/DataFunctions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/PlantPage.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/RowPage.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/SubfieldPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class GenericListViewAction extends AbstractToolbarAction {
  String _type;
  GenericListViewAction(
    this._type,
  );

  @override
  String getName(
    BuildContext context,
  ) {
    var uiName = getFemTabNames(context)[_type];
    return uiName;
  }

  String getFemTabName() {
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
              projectSnap.connectionState == ConnectionState.waiting ||
              projectSnap.data == null) {
            return SmashCircularProgress(
                label: AppLocalizations.of(context)!.loadingData);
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
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.noDatafunctionAvailableForType + _type);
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
        FormUrlItemsSetterHelper.removeRowSilently(context);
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

        var rowId = GenericListRow(map['id']!, dataItem.getLabel(), _type);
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
  GenericListRow(this.thisId, this.thisLabel, this.ffn, {Key? key})
      : super(key: key);

  @override
  State<GenericListRow> createState() => _GenericListRowState();
}

class _GenericListRowState extends State<GenericListRow> {
  List<Widget> statsWidgets = [];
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
      FormUrlItemsSetterHelper.removeFieldSilently(context);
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
      FormUrlItemsSetterHelper.removeSubFieldSilently(context);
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
      FormUrlItemsSetterHelper.removeRowSilently(context);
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
      FormUrlItemsSetterHelper.removePlantSilently(context);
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
      FormUrlItemsSetterHelper.setSubFieldSilently(context, subFields[0].id);
      return SubfieldPage();
    } else if (ffn == "Row") {
      List<FieldRow> rows = await femApi.getRows(
          selectionState.farm.id, selectionState.field?.id,
          subfieldId: selectionState.subfield?.id, rowId: thisId);
      if (rows.length != 1) {
        return null;
      }
      selectionState.onRowSelection(rows[0]);
      FormUrlItemsSetterHelper.setRowSilently(context, rows[0].id);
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
      FormUrlItemsSetterHelper.setPlantSilently(context, plants[0].id);
      return PlantPage();
    } else {
      return GenericFormView(ffn, thisId);
    }
  }
}
