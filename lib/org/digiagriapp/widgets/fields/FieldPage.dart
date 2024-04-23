import 'package:DigiAgriApp/main.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/FieldChartsViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/FieldImagesViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/FieldInfoViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/GenericListViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

/// Page that shows the field data.
///
/// This includes the map and info parts and the charts available from the
/// downloaded data.
class FieldPage extends StatefulWidget {
  const FieldPage({Key? key}) : super(key: key);

  @override
  State<FieldPage> createState() => _FieldPageState();
}

class _FieldPageState extends State<FieldPage> {
  late bool _isLandscape;
  late bool _isLargeScreen;
  List<ChartData>? dataList;
  List<ChartData>? remoteList;
  List<IrrigationData>? irriList;
  List<MaterialData>? materialList;
  List<bool> expansionPanelItemIsOpenList = [];
  late List<String> selectedPlants;
  late List<AbstractToolbarAction> actionsList;

  Widget? mainWidget;
  AbstractToolbarAction? currentAction;

  @override
  void initState() {
    super.initState();

    selectedPlants = [];

    actionsList = [
      FieldInfoViewAction(),
      FieldImagesViewAction(),
      FieldChartsViewAction(),
      GenericListViewAction(FemFormNames.MATERIAL, false),
      GenericListViewAction(FemFormNames.IRRIGATION, false),
      GenericListViewAction(
        FemFormNames.OPERATION,
        false,
      ),
      GenericListViewAction(
        FemFormNames.TREATMENT,
        false,
      ),
      GenericListViewAction(
        FemFormNames.OBSERVATION,
        false,
      ),
      GenericListViewAction(
        FemFormNames.MEASURE,
        false,
      ),
      GenericListViewAction(
        FemFormNames.SUBFIELD,
        false,
      ),
      GenericListViewAction(
        FemFormNames.ROWS,
        false,
      ),
      GenericListViewAction(FemFormNames.PLANTS, true),
    ];
  }

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    _isLandscape = !ScreenUtilities.isPortrait(context);
    _isLargeScreen = !ScreenUtilities.isLargeScreen(context);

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

    setState(() {
      actionsList = [
        FieldInfoViewAction(),
        FieldImagesViewAction(),
        FieldChartsViewAction(),
        GenericListViewAction(FemFormNames.MATERIAL, false),
        GenericListViewAction(FemFormNames.IRRIGATION, false),
        GenericListViewAction(FemFormNames.OPERATION, false),
        GenericListViewAction(FemFormNames.TREATMENT, false),
        GenericListViewAction(FemFormNames.OBSERVATION, false),
        GenericListViewAction(FemFormNames.MEASURE, false),
        GenericListViewAction(FemFormNames.SUBFIELD, false),
        GenericListViewAction(FemFormNames.ROWS, false),
        GenericListViewAction(FemFormNames.PLANTS, true),
      ];
    });

    var lowBarHeight = 60.0;
    var inset = 15.0;
    var bottomBarActionWidgets = <Widget>[
      SizedBox(width: inset, child: Container())
    ];
    for (var action in actionsList) {
      bottomBarActionWidgets.add(TextButton(
        // style: SmashUI.defaultFlatButtonStyle(color: FemColors.mainBackground),
        child: action.getActionTitleWidget(),
        onPressed: () async {
          mainWidget = action.getViewWidget(context);
          currentAction = action;
          setState(() {});
        },
      ));
      bottomBarActionWidgets.add(SizedBox(width: inset, child: Container()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText("${currentAction!.getName()}",
              bold: true, color: FemColors.mainBackground),
        ),
        actions: [
          Row(
            children: [
              if (context
                      .watch<SelectedRowsNotifier>()
                      .selectedRows
                      .isNotEmpty &&
                  currentAction!.getName() == "Plant")
                IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                GenericFormView("Operation", -1, canEdit: true),
                          ));
                    },
                    tooltip: AppLocalizations.of(context)!.setOperations,
                    icon: Icon(MdiIcons.cog)),
              if (currentAction != null && currentAction!.canAddNew())
                IconButton(
                    onPressed: () {
                      currentAction!.addNewAction(context);
                    },
                    tooltip: AppLocalizations.of(context)!.addNew,
                    icon: Icon(MdiIcons.plus))
            ],
          )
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
        height: lowBarHeight,
        color: FemColors.mainDecorations,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: bottomBarActionWidgets,
          ),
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
