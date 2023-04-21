import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/rowdata_widgets.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

class RowWidget extends StatefulWidget {
  final int farmId;
  final Field field;
  final FieldRow row;
  const RowWidget(this.farmId, this.field, this.row, {Key? key})
      : super(key: key);

  @override
  State<RowWidget> createState() => _RowWidgetState();
}

class _RowWidgetState extends State<RowWidget> {
  List<Widget> statsWidgets = [];
  late String title;
  late bool _isLargeScreen;
  late double _screenWidth;
  late int farmId;
  late int fieldId;
  late Field field;
  late FieldRow row;

  @override
  void initState() {
    for (MapEntry entry in widget.row.statsMap.entries) {
      statsWidgets.add(SmashUI.normalText("${entry.key}: ${entry.value}"));
    }
    title = widget.row.name;
    farmId = widget.farmId;
    field = widget.field;
    fieldId = field.id;
    row = widget.row;
  }

  @override
  Widget build(BuildContext context) {
    _screenWidth = ScreenUtilities.getWidth(context);
    _isLargeScreen = ScreenUtilities.isLargeScreen(context);
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
    var culti = row.currentCulti.split(',')[0];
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
                  title: SmashUI.titleText(title,
                      bold: true,
                      color: FemColors.mainDecorations,
                      textAlign: TextAlign.center),
                  subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SmashUI.normalText("Current cultivation: $culti"),
                      ])),
            ),
            if (_isLargeScreen)
              Expanded(
                flex: 3,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  title: SmashUI.titleText("Statistics",
                      bold: true,
                      color: FemColors.mainDecorations,
                      textAlign: TextAlign.center),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: statsWidgets,
                  ),
                ),
              ),
            IconButton(
                iconSize: imagesWidth / 2.0,
                color: FemColors.mainDecorations,
                onPressed: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => RowDataPage(
                              farmId: farmId, field: field, row: row)));
                },
                icon: const Icon(MdiIcons.play))
          ],
        ),
      ),
    );
  }
}
