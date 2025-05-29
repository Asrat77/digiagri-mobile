import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

import 'DataFunctions.dart';

class GenericFormView extends StatefulWidget {
  final String dataTypeName;
  final String title;
  final int id;
  final bool canEdit;
  final bool editMode;
  final bool doScaffold;
  final List<int> sequentialPlantList;
  final initialData;
  final bool? hideBackButton;
  final bool returnPop;
  final bool excludeFields;
  List<String>? excludeKeys;
  PresentationMode? presentationMode;
  List<FormItemTypeConverter>? formItemTypeConverters;

  GenericFormView(this.dataTypeName, this.id,
      {Key? key,
      this.title = "",
      this.canEdit = true,
      this.editMode = false,
      this.doScaffold = true,
      this.sequentialPlantList = const [],
      this.initialData,
      this.hideBackButton,
      this.presentationMode,
      this.returnPop = true,
      this.excludeFields = false,
      this.excludeKeys,
      this.formItemTypeConverters})
      : super(key: key);

  @override
  State<GenericFormView> createState() =>
      _GenericFormViewState(dataTypeName, editMode, excludeFields,
          excludeKeys: excludeKeys,
          formItemTypeConverters: formItemTypeConverters);
}

class _GenericFormViewState extends State<GenericFormView> {
  bool _editMode;
  bool _doExcludeFields;
  String _dataTypeName;
  Key _refreshKey = UniqueKey();
  int sequentialPlantIndex = 0;
  List<String>? excludeKeys;
  List<FormItemTypeConverter>? formItemTypeConverters;

  late FemFormHelper formHelper;
  var _data;

  _GenericFormViewState(
      this._dataTypeName, this._editMode, this._doExcludeFields,
      {this.excludeKeys = null, this.formItemTypeConverters = null}) {
    formHelper = FemFormHelper(_dataTypeName,
        exclude: _doExcludeFields, excludeKeys: excludeKeys);
  }

  void clearFormState() {
    setState(() {
      _data = null;
      formHelper = FemFormHelper(_dataTypeName,
          exclude: _doExcludeFields, excludeKeys: excludeKeys);
      // ! TODO check if here also applyFormItemTypeConverters(formHelper);
      _refreshKey = UniqueKey(); // Generate a new key to refresh the form
    });
  }

  void applyFormItemTypeConverters(FemFormHelper formHelper) {
    if (formItemTypeConverters != null && formItemTypeConverters!.isNotEmpty) {
      var section = formHelper.getSection();
      for (var converter in formItemTypeConverters!) {
        converter.applyTo(section);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var mainWidget = FutureBuilder(
      future: getData(),
      // initialData: InitialData,
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasError) {
          return SmashUI.errorWidget(snapshot.error.toString());
        } else if (snapshot.connectionState == ConnectionState.none ||
            snapshot.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        Widget widget = snapshot.data! as Widget;

        return widget;
      },
    );

    String title = widget.title;
    if (title.isEmpty) {
      if (widget.id == -1) {
        title = "${widget.dataTypeName} - create new";
      } else {
        title = "${widget.dataTypeName} - id: ${widget.id}";
      }
    }

    var fab = null;
    var fabLoc = null;
    if (widget.canEdit) {
      fab = FloatingActionButton(
        onPressed: () async {
          _editMode = !_editMode;
          if (!_editMode) {
            if (GeometryEditManager().isEditing()) {
              var errtext = AppLocalizations.of(context)!.stillEditingGeometry;
              errtext +=
                  AppLocalizations.of(context)!.pleaseFinishEditingBeforeSaving;
              SmashDialogs.showErrorDialog(context, errtext);
              return;
            }

            // save the data
            _data = formHelper.getFormChangedData();
            _refreshKey = UniqueKey();

            var uploadFunction =
                DataFunctions.DATA_UPLOAD_FUNCTION[widget.dataTypeName];
            String? error = await uploadFunction!(context, widget.id, _data);

            if (error != null) {
              SmashDialogs.showErrorDialog(context, error);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(error),
                  backgroundColor: Colors.red,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text(AppLocalizations.of(context)!.savedSuccessfully),
                ),
              );
              // trigger list reload
              GenericReloader provider =
                  Provider.of<GenericReloader>(context, listen: false);
              if (widget.returnPop) {
                Navigator.pop(context);
              } else {
                clearFormState();
                this.build(context);
              }
              provider.reload();
            }
          } else {
            setState(() {});
          }
        },
        tooltip: _editMode
            ? AppLocalizations.of(context)!.save
            : AppLocalizations.of(context)!.enterEditMode,
        child: _editMode ? Icon(MdiIcons.contentSave) : Icon(MdiIcons.pencil),
      );
      // fabLoc = FloatingActionButtonLocation.endFloat;
    }

    if (widget.doScaffold) {
      return Scaffold(
        key: _refreshKey,
        appBar: AppBar(
          automaticallyImplyLeading: widget.hideBackButton == null,
          title: Padding(
            padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
            child: SmashUI.titleText(title,
                bold: true, color: FemColors.mainBackground),
          ),
          actions: widget.sequentialPlantList.isNotEmpty
              ? [
                  IconButton(
                      onPressed: sequentialPlantIndex == 0
                          ? null
                          : () {
                              setState(() {
                                sequentialPlantIndex = sequentialPlantIndex - 1;
                              });
                              _data["plant"] = [
                                widget.sequentialPlantList[sequentialPlantIndex]
                              ];
                            },
                      icon: Icon(Icons.arrow_back)),
                  IconButton(
                      onPressed: sequentialPlantIndex ==
                              widget.sequentialPlantList.length - 1
                          ? null
                          : () {
                              setState(() {
                                sequentialPlantIndex = sequentialPlantIndex + 1;
                              });
                              _data["plant"] = [
                                widget.sequentialPlantList[sequentialPlantIndex]
                              ];
                            },
                      icon: Icon(Icons.arrow_forward))
                ]
              : null,
        ),
        body: mainWidget,
        floatingActionButtonLocation: fabLoc,
        floatingActionButton: fab,
      );
    } else {
      return mainWidget;
    }
  }

  Future<Widget> getData() async {
    var dataFunction =
        DataFunctions.DATA_RETRIEVER_FUNCTION[widget.dataTypeName];
    if (dataFunction == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.noDatafunctionAvailableForType +
              "${widget.dataTypeName}.");
    }
    if (_data == null) {
      if (widget.id == -1) {
        // new object creation
        var creatorFunction =
            DataFunctions.DATA_CREATOR_FUNCTION[widget.dataTypeName];
        _data = creatorFunction!();
        _editMode = true;

        if (widget.initialData != null) _data.addAll(widget.initialData);
      } else {
        var dataObj = await dataFunction(context, widget.id);
        if (dataObj is Widget) {
          return dataObj;
        }

        _data = dataObj.toMap();
      }
    }

    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    var token = await femApi!.getToken();
    FormsNetworkSupporter().addHeader("Authorization", "TOKEN ${token}");

    formHelper.setData(_data);
    applyFormItemTypeConverters(formHelper);

    if (widget.presentationMode == null) {
      widget.presentationMode = PresentationMode();
      widget.presentationMode!.detailMode = DetailMode.NORMAL;
      widget.presentationMode!.labelTextColor = FemColors.mainDecorationsDarker;
      widget.presentationMode!.doValueBold = false;
      widget.presentationMode!.doLabelBold = true;
    }
    if (_editMode) {
      widget.presentationMode!.isReadOnly = false;
      widget.presentationMode!.doIgnoreEmpties = false;
    } else {
      widget.presentationMode!.isReadOnly = true;
      widget.presentationMode!.doIgnoreEmpties = true;
    }

    return MasterDetailPage(
      formHelper,
      doScaffold: false,
      presentationMode: widget.presentationMode,
    );
  }
}
