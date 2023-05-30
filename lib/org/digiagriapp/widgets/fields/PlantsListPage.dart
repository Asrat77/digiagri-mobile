import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/GenericFormView.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/PlantPage.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

class PlantsListPage extends StatefulWidget {
  PlantsListPage(this.farmId, this.field, this.plant, {Key? key, FieldRow? row})
      : super(key: key);

  final int farmId;
  final Field field;
  final FieldPlant plant;
  FieldRow? row;

  @override
  State<PlantsListPage> createState() => _PlantsListPageState();
}

class _PlantsListPageState extends State<PlantsListPage> {
  List<Widget> statsWidgets = [];
  late String title;
  late bool _isLargeScreen;
  late double _screenWidth;
  late int farmId;
  late int fieldId;
  late Field field;
  late FieldPlant plant;
  late FieldRow? row;
  late PlantPage pdp;

  @override
  void initState() {
    super.initState();
    for (MapEntry entry in widget.plant.statsMap.entries) {
      statsWidgets.add(SmashUI.normalText("${entry.key}: ${entry.value}"));
    }
    title = widget.plant.name;
    farmId = widget.farmId;
    field = widget.field;
    fieldId = field.id;
    plant = widget.plant;
    row = widget.row;
  }

  @override
  Widget build(BuildContext context) {
    _screenWidth = ScreenUtilities.getWidth(context);
    _isLargeScreen = ScreenUtilities.isLargeScreen(context);
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
    var culti = plant.currentCulti.split(',')[0];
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
                    ]),
              ),
            ),
            if (_isLargeScreen && statsWidgets.isNotEmpty)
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
                        builder: (context) =>
                            GenericFormView(FemFormNames.PLANTS, plant.id),
                        // PlantPage(farmId, field,
                        //     plant: plant, row: row)
                      ));
                },
                icon: const Icon(MdiIcons.play))
          ],
        ),
      ),
    );
  }
}
