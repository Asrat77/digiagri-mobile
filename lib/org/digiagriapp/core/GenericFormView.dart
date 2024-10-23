import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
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
  //final List<String> excludeFields;
  final bool excludeFields;

  GenericFormView(this.dataTypeName, this.id,
      {Key? key,
      this.title = "",
      this.canEdit = true,
      this.editMode = false,
      this.doScaffold = true,
      this.sequentialPlantList = const [],
      this.initialData,
      this.hideBackButton,
      this.returnPop = true,
      this.excludeFields = false})
      //this.excludeFields = const []})
      : super(key: key);

  @override
  State<GenericFormView> createState() =>
      _GenericFormViewState(dataTypeName, editMode);
}

class _GenericFormViewState extends State<GenericFormView> {
  bool _editMode;
  String _dataTypeName;
  Key _refreshKey = UniqueKey();
  int sequentialPlantIndex = 0;

  late FemFormHelper formHelper;
  var _data;

  _GenericFormViewState(this._dataTypeName, this._editMode) {
    formHelper = FemFormHelper(_dataTypeName);
    // if (widget.excludeFields.length > 0){
    //   formHelper.getHideFormItems(widget.excludeFields);
    // }
    // THIS CHECK RETURN ERROR:
    // Null check operator used on null value
    //if (widget.excludeFields == true) {
    formHelper.getHideFormItems();
    //}
  }

  void clearFormState() {
    setState(() {
      _data = null;
      formHelper = FemFormHelper(_dataTypeName);
      _refreshKey = UniqueKey(); // Generate a new key to refresh the form
    });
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
          return SmashCircularProgress(label: "Loading data...");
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
              SmashDialogs.showErrorDialog(context,
                  "You are still editing a geometry. Please finish editing before saving.");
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
            } else {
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
        tooltip: _editMode ? 'Save' : 'Enter edit mode',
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
          "No data function available for type: ${widget.dataTypeName}.");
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

    PresentationMode presentationMode = PresentationMode();
    if (_editMode) {
      presentationMode.isReadOnly = false;
      presentationMode.doIgnoreEmpties = false;
    } else {
      presentationMode.isReadOnly = true;
      presentationMode.doIgnoreEmpties = true;
    }
    presentationMode.detailMode = DetailMode.NORMAL;
    presentationMode.labelTextColor = FemColors.mainDecorationsDarker;
    presentationMode.doValueBold = false;
    presentationMode.doLabelBold = true;

    return MasterDetailPage(
      formHelper,
      doScaffold: false,
      presentationMode: presentationMode,
    );
  }
}
