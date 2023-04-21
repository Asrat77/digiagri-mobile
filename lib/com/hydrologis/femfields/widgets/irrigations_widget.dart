import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/irrigationdata_widgets.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

class IrrigationWidget extends StatefulWidget {
  final int farmId;
  final Field field;
  final IrrigationData irrigation;
  final FieldRow? row;
  final SubField? subfield;
  const IrrigationWidget(
    this.farmId,
    this.field,
    this.irrigation, {
    Key? key,
    this.row,
    this.subfield,
  }) : super(key: key);

  @override
  State<IrrigationWidget> createState() => _IrrigationWidgetState();
}

class _IrrigationWidgetState extends State<IrrigationWidget> {
  List<Widget> statsWidgets = [];
  late String title;
  late String subtitle;
  late bool _isLargeScreen;
  late double _screenWidth;
  late int farmId;
  late int fieldId;
  late Field field;
  late IrrigationData irrigation;
  late FieldRow? row;
  late SubField? subfield;

  @override
  void initState() {
    title = widget.irrigation.irriType;
    subtitle = "";
    for (var opening in widget.irrigation.openings) {
      OpeningData open = OpeningData()..populateFromMap(opening);
      subtitle += "${open.toString()} \n";
    }
    farmId = widget.farmId;
    field = widget.field;
    fieldId = field.id;
    irrigation = widget.irrigation;
    row = widget.row;
    subfield = widget.subfield;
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
                  title: SmashUI.titleText(title,
                      bold: true,
                      color: FemColors.mainDecorations,
                      textAlign: TextAlign.center),
                  subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SmashUI.normalText(subtitle),
                      ])),
            ),
            IconButton(
                iconSize: imagesWidth / 2.0,
                color: FemColors.mainDecorations,
                onPressed: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => IrrigationDataPage(
                                farmId,
                                field,
                                irrigation.id,
                                row: row,
                                subfield: subfield,
                              )));
                },
                icon: const Icon(MdiIcons.play))
          ],
        ),
      ),
    );
  }
}
