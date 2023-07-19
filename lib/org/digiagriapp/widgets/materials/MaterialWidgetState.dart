import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/materials/MaterialDataPage.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

class MaterialWidget extends StatefulWidget {
  final int farmId;
  final Field field;
  final MaterialData material;
  final FieldRow? row;
  final FieldPlant? plant;
  const MaterialWidget(
    this.farmId,
    this.field,
    this.material, {
    Key? key,
    this.row,
    this.plant,
  }) : super(key: key);

  @override
  State<MaterialWidget> createState() => _MaterialWidgetState();
}

class _MaterialWidgetState extends State<MaterialWidget> {
  List<Widget> statsWidgets = [];
  late String title;
  late String subtitle;
  late bool _isLargeScreen;
  late double _screenWidth;
  late int farmId;
  late int fieldId;
  late Field field;
  late MaterialData material;
  late FieldRow? row;
  late FieldPlant? plant;

  @override
  void initState() {
    title = "${widget.material.specie} ${widget.material.variety}";
    subtitle = "${widget.material.start} ";
    if (widget.material.end != null) {
      subtitle += " ${widget.material.end}";
    }
    farmId = widget.farmId;
    field = widget.field;
    fieldId = field.id;
    material = widget.material;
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
                          builder: (context) => MaterialDataPage(
                                farmId,
                                field,
                                material.id,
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
