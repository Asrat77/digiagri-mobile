import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
import 'package:digiagriapp/org/digiagriapp/core/GenericFormView.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/RowPage.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

class GeneralListPage extends StatefulWidget {
  final int thisId;
  final String thisLabel;
  final String ffn;
  const GeneralListPage(this.thisId, this.thisLabel, this.ffn, {Key? key})
      : super(key: key);

  @override
  State<GeneralListPage> createState() => _GeneralListPageState();
}

class _GeneralListPageState extends State<GeneralListPage> {
  List<Widget> statsWidgets = [];
  late bool _isLargeScreen;
  late double _screenWidth;
  late int thisId;
  late String thisLabel;
  late String ffn;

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
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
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
            Expanded(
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
            ),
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
            IconButton(
                iconSize: imagesWidth / 2.0,
                color: FemColors.mainDecorations,
                onPressed: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GenericFormView(ffn, thisId),
                        // RowPage(farmId: farmId, field: field, row: row),
                      ));
                },
                icon: const Icon(MdiIcons.play))
          ],
        ),
      ),
    );
  }
}
