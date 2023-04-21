import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/designdata_widgets.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

class DesignWidget extends StatefulWidget {
  final int farmId;
  final Field field;
  final DesignData design;
  final FieldRow? row;
  final FieldPlant? plant;
  const DesignWidget(
    this.farmId,
    this.field,
    this.design, {
    Key? key,
    this.row,
    this.plant,
  }) : super(key: key);

  @override
  State<DesignWidget> createState() => _RowWidgetState();
}

class _RowWidgetState extends State<DesignWidget> {
  List<Widget> statsWidgets = [];
  late String title;
  late String subtitle;
  late bool _isLargeScreen;
  late double _screenWidth;
  late int farmId;
  late int fieldId;
  late Field field;
  late DesignData design;
  late FieldRow? row;
  late FieldPlant? plant;

  @override
  void initState() {
    title = "${widget.design.specie} ${widget.design.variety}";
    subtitle = "${widget.design.start} ";
    if (widget.design.end != null) {
      subtitle += " ${widget.design.end}";
    }
    farmId = widget.farmId;
    field = widget.field;
    fieldId = field.id;
    design = widget.design;
    row = widget.row;
    plant = widget.plant;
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
                          builder: (context) => DesignDataPage(
                                farmId,
                                field,
                                design.id,
                                plant: plant,
                                row: row,
                              )));
                },
                icon: const Icon(MdiIcons.play))
          ],
        ),
      ),
    );
  }
}
