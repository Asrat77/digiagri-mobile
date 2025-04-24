import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/GenericListViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/SubFieldInfoViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/main.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
  late bool _isLandscape;
  late bool _isLargeScreen;
  List<IrrigationData>? irriList;
  List<MaterialData>? materialList;
  List<bool> expansionPanelItemIsOpenList = [];

  var actionsList = <AbstractToolbarAction>[
    SubFieldInfoViewAction(),
    GenericListViewAction(
      FemFormNames.MATERIAL,
    ),
    GenericListViewAction(
      FemFormNames.IRRIGATION,
    ),
    GenericListViewAction(
      FemFormNames.OPERATION,
    ),
    GenericListViewAction(
      FemFormNames.TREATMENT,
    ),
    GenericListViewAction(
      FemFormNames.OBSERVATION,
    ),
    GenericListViewAction(
      FemFormNames.MEASURE,
    ),
    GenericListViewAction(
      FemFormNames.ROWS,
    ),
    GenericListViewAction(
      FemFormNames.PLANTS,
    ),
  ];

  Widget? mainWidget;
  AbstractToolbarAction? currentAction;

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
        child: SmashUI.errorWidget(AppLocalizations.of(context)!
            .pleaseLoginToTheServerInTheSettingsPageToUseTheApp),
      );
    } else {
      if (mainWidget == null) {
        mainWidget = actionsList[0].getViewWidget(context);
        currentAction = actionsList[0];
      }
    }

    var lowBarHeight = 60.0;
    var inset = 15.0;
    var bottomBarActionWidgets = <Widget>[
      SizedBox(width: inset, child: Container())
    ];
    for (var action in actionsList) {
      bottomBarActionWidgets.add(TextButton(
        //style: SmashUI.defaultFlatButtonStyle(color: FemColors.mainBackground),
        child: action.getActionTitleWidget(context),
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
          child: SmashUI.titleText("${currentAction!.getName(context)}",
              bold: true, color: FemColors.mainBackground),
        ),
        actions: [
          if (currentAction != null && currentAction!.canAddNew())
            IconButton(
                onPressed: () {
                  currentAction!.addNewAction(context);
                },
                tooltip: AppLocalizations.of(context)!.addNew,
                icon: Icon(MdiIcons.plus))
        ],
        leadingWidth: 125,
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
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FemHomePage(
                            title: APP_NAME,
                          ),
                        ));
                  },
                  icon: const Icon(Icons.home),
                  tooltip: AppLocalizations.of(context)!.goHome,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                    selectionState.onSubFieldSelection(null);
                  },
                  tooltip: AppLocalizations.of(context)!.goBack,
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
        // child: Padding(
        //   padding: const EdgeInsets.all(3.0),
        //   child: Scrollbar(
        //     controller: scrollController,
        //     child: ListView.builder(
        //       physics: const AlwaysScrollableScrollPhysics(),
        //       scrollDirection: Axis.horizontal,
        //       itemCount: bottomBarActionWidgets.length,
        //       itemBuilder: (BuildContext context, int index) {
        //         return bottomBarActionWidgets[index];
        //       },
        //       controller: scrollController,
        //     ),
        //     //  ListView.builder(
        //     //   scrollDirection: Axis.horizontal,
        //     //   children: bottomBarActionWidgets,
        //     // ),
        //   ),
        // )
        // SingleChildScrollView(
        //   scrollDirection: Axis.horizontal,
        //   child: Row(
        //     mainAxisSize: MainAxisSize.min,
        //     children: bottomBarActionWidgets,
        //   ),
        // ),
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
