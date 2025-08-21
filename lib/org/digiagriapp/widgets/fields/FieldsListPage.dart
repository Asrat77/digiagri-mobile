import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/FieldsListAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/GenericListViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/experiment/ExperimentListAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/MapViewAction.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';

/// Page that shows the fields list for a given [Farm].
class FieldsListPage extends StatefulWidget {
  const FieldsListPage({Key? key}) : super(key: key);

  @override
  State<FieldsListPage> createState() => _FieldsListPageState();
}

class _FieldsListPageState extends State<FieldsListPage> {
  var actionsList = <AbstractToolbarAction>[
    FieldsListAction(),
    MapViewAction(),
    GenericListViewAction(
      FemFormNames.MACHINERYS,
    ),
    ExperimentsListAction(),
    //SamplingViewAction(),
  ];
  var firstWindow;

  Widget? visibleWidget;
  AbstractToolbarAction? currentAction;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);

    firstWindow = GpPreferences()
        .getStringSync(FemApi.APP_FIRST_WINDOW, FemDefaultConfig.firstWindow);
    if (projectState.getToken() == null) {
      visibleWidget = Center(
        child: SmashUI.errorWidget(AppLocalizations.of(context)!
            .pleaseLoginToTheServerInTheSettingsPageToUseTheApp),
      );
    } else {
      if (visibleWidget == null) {
        if (firstWindow == "map") {
          visibleWidget = actionsList[1].getViewWidget(context);
          currentAction = actionsList[1];
        } else {
          visibleWidget = actionsList[0].getViewWidget(context);
          currentAction = actionsList[0];
        }
      }
    }
    var inset = 15.0;
    var bottomBarActionWidgets = <Widget>[
      SizedBox(width: inset, child: Container())
    ];
    for (var action in actionsList) {
      bottomBarActionWidgets.add(TextButton(
        //style: SmashUI.defaultFlatButtonStyle(color: FemColors.mainBackground),
        child: action.getActionTitleWidget(context),
        onPressed: () async {
          visibleWidget = action.getViewWidget(context);
          currentAction = action;
          setState(() {});
        },
      ));
      bottomBarActionWidgets.add(SizedBox(width: inset, child: Container()));
    }

    return Scaffold(
      appBar: AppBar(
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
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText(currentAction!.getName(context),
              bold: true, color: FemColors.mainBackground),
        ),
        actions: [
          if (currentAction != null && currentAction!.canAddNew())
            IconButton(
                onPressed: () {
                  if (currentAction != null) {
                    currentAction!.addNewAction(context);
                  }
                },
                tooltip: AppLocalizations.of(context)!.addNew,
                icon: Icon(MdiIcons.plus))
        ],
      ),
      body: visibleWidget!,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        height: 60.0,
        color: FemColors.mainDecorations,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: bottomBarActionWidgets,
          ),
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
      // floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {},
      //   tooltip: 'Add new field',
      //   child: const Icon(Icons.add),
      // ),
    );
  }
}
