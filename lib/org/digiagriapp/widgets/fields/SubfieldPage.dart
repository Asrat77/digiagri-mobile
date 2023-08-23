import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/GenericListViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/SubFieldInfoViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

/// Page that shows the field data.
///
/// This includes the map and info parts and the charts available from the
/// downloaded data.
class SubfieldPage extends StatefulWidget {
  const SubfieldPage({Key? key}) : super(key: key);

  @override
  State<SubfieldPage> createState() => _SubfieldPageState();
}

class _SubfieldPageState extends State<SubfieldPage> {
  List<IrrigationData>? irriList;
  List<MaterialData>? materialList;
  List<bool> expansionPanelItemIsOpenList = [];

  var actionsList = <AbstractToolbarAction>[
    SubFieldInfoViewAction(),
    // FieldChartsViewAction(),
    // GenericListViewAction(FemFormNames.MATERIAL),
    // GenericListViewAction(FemFormNames.IRRIGATION),
    // GenericListViewAction(FemFormNames.OPERATION),
    GenericListViewAction(FemFormNames.TREATMENT),
    // GenericListViewAction(FemFormNames.SUBFIELD),
    GenericListViewAction(FemFormNames.ROWS),
    GenericListViewAction(FemFormNames.PLANTS),
  ];

  Widget? mainWidget;
  AbstractToolbarAction? currentAction;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);

    if (projectState.getToken() == null) {
      mainWidget = Center(
        child: SmashUI.errorWidget(
            "Please login to the server in the settings page to use the app."),
      );
    } else {
      if (mainWidget == null) {
        mainWidget = actionsList[0].getViewWidget(context);
        currentAction = actionsList[0];
      }
    }

    var bottomBarActionWidgets = <Widget>[Spacer(flex: 1)];
    for (var action in actionsList) {
      bottomBarActionWidgets.add(TextButton(
        style: SmashUI.defaultFlatButtonStyle(color: FemColors.mainBackground),
        child: action.getActionTitleWidget(),
        onPressed: () async {
          mainWidget = action.getViewWidget(context);
          currentAction = action;
          setState(() {});
        },
      ));
      bottomBarActionWidgets.add(Spacer(flex: 1));
    }

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText("${currentAction!.getName()}",
              bold: true, color: FemColors.mainBackground),
        ),
        actions: [
          IconButton(
              onPressed: () {
                currentAction?.addNewAction(context);
              },
              tooltip: 'Add new',
              icon: Icon(MdiIcons.plus))
        ],
        leadingWidth: 100,
        leading: Builder(
          builder: (BuildContext context) {
            return Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  tooltip:
                      MaterialLocalizations.of(context).openAppDrawerTooltip,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        ),
      ),
      drawer: Drawer(
          child: ListView(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            color: FemColors.mainBackground,
            child: DrawerHeader(child: Image.asset("assets/logo.png")),
          ),
          Column(children: FemUI.getDrawerTilesList(context)),
        ],
      )),
      body: mainWidget,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        height: 60,
        color: FemColors.mainDecorations,
        child: Row(
          children: bottomBarActionWidgets,
        ),
      ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {},
      //   tooltip: 'Edit field',
      //   child: const Icon(MdiIcons.pencil),
      // ),
    );
  }
}
