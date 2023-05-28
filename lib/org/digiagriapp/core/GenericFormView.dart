import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/Forms.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class GenericFormView extends StatefulWidget {
  String dataTypeName;
  String? title;
  int id;
  GenericFormView(this.dataTypeName, this.id, {Key? key, this.title})
      : super(key: key);

  @override
  State<GenericFormView> createState() => _GenericFormViewState();
}

class _GenericFormViewState extends State<GenericFormView> {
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

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText(widget.title ?? "",
              bold: true, color: FemColors.mainBackground),
        ),
      ),
      body: mainWidget,
    );
  }

  Future<Widget> getData() async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: true);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: true);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    List<FieldPlant> plants = await femApi.getFieldPlants(
        selectionState.farm.id, selectionState.field!.id,
        plantId: widget.id);
    if (plants.length != 1) {
      return SmashUI.errorWidget("Unable to retrieve plant of id ${widget.id}");
    }
    var plantsMap = plants[0].toMap();

    var formHelper = FemFormHelper(widget.dataTypeName);
    formHelper.setData(plantsMap);

    return MasterDetailPage(formHelper, doScaffold: false, isReadOnly: false);
  }
}
