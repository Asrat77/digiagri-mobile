import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/Forms.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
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
  GenericFormView(this.dataTypeName, this.id,
      {Key? key, this.title = "", this.canEdit = true, this.editMode = false})
      : super(key: key);

  @override
  State<GenericFormView> createState() => _GenericFormViewState(editMode);
}

class _GenericFormViewState extends State<GenericFormView> {
  bool _editMode;
  _GenericFormViewState(this._editMode);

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
      title = "${widget.dataTypeName} - id: ${widget.id}";
    }

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText(title,
              bold: true, color: FemColors.mainBackground),
        ),
      ),
      body: mainWidget,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: widget.canEdit
          ? FloatingActionButton(
              onPressed: () {
                _editMode = !_editMode;
                setState(() {});
              },
              tooltip: _editMode ? 'Save' : 'Enter edit mode',
              child: _editMode
                  ? const Icon(MdiIcons.contentSave)
                  : const Icon(MdiIcons.pencil),
            )
          : null,
    );
  }

  Future<Widget> getData() async {
    var dataFunction =
        DataFunctions.DATA_RETRIEVER_FUNCTION[widget.dataTypeName];
    if (dataFunction == null) {
      return SmashUI.errorWidget(
          "No datafunction available for type: ${widget.dataTypeName}.");
    }
    var data = await dataFunction(context, widget.id);
    if (data is Widget) {
      return data;
    }

    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    var token = await femApi!.getToken();
    FormsNetworkSupporter().addHeader("Authorization", "TOKEN ${token}");

    var formHelper = FemFormHelper(widget.dataTypeName);
    formHelper.setData(data);

    return MasterDetailPage(formHelper,
        doScaffold: false, isReadOnly: !_editMode);
  }
}
