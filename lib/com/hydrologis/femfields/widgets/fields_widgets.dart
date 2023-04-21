import 'dart:convert';

import 'package:femfields/com/hydrologis/femfields/core/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:femfields/com/hydrologis/femfields/widgets/fielddata_widgets.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';

/// Page that shows the fields list for a given [Farm].
class FieldsPage extends StatefulWidget {
  const FieldsPage({Key? key, required this.farm}) : super(key: key);
  final Farm farm;

  @override
  State<FieldsPage> createState() => _FieldsPageState();
}

class _FieldsPageState extends State<FieldsPage> {
  late double _screenWidth;
  late bool _isLargeScreen;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: true);
    _screenWidth = ScreenUtilities.getWidth(context);
    _isLargeScreen = ScreenUtilities.isLargeScreen(context);

    Widget? mainWidget;
    if (projectState.getToken() == null) {
      mainWidget = Center(
        child: SmashUI.errorWidget(
            "Please login to the server in the settings page to use the app."),
      );
    } else {
      mainWidget = FutureBuilder(
        builder: (context, projectSnap) {
          if (projectSnap.hasError) {
            return SmashUI.errorWidget(projectSnap.error.toString());
          } else if (projectSnap.connectionState == ConnectionState.none ||
              projectSnap.data == null) {
            return SmashCircularProgress(label: "Loading data...");
          }

          List<Widget> rows = projectSnap.data! as List<Widget>;

          return SingleChildScrollView(
            child: Column(
              children: rows,
            ),
          );
        },
        future: getFields(context, projectState, widget.farm.id),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText("Fields for farm: ${widget.farm.name}",
              bold: true, color: FemColors.mainBackground),
        ),
      ),
      body: mainWidget,
    );
  }

  /// Get the fields data from the server for a given [farmId] and generate
  /// all widgets from these.
  Future<List<Widget>> getFields(
      BuildContext context, FemProjectState projectState, int farmId) async {
    List<Widget> rows = [];
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return rows;
    }
    var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
    List<Field> fieldsList = await femApi.getFields(farmId);
    for (Field field in fieldsList) {
      var culti = field.currentCulti.split(',')[0];
      Widget? imageWidget;
      if (field.imageB64.isEmpty) {
        imageWidget = Icon(
          MdiIcons.tractor,
          size: imagesWidth,
          color: FemColors.mainDecorations,
        );
      } else {
        imageWidget = Image.memory(
          base64Decode(field.imageB64),
          width: imagesWidth,
          height: imagesWidth,
        );
      }

      List<Widget> statsWidgets = [];
      for (MapEntry entry in field.statsMap.entries) {
        statsWidgets.add(SmashUI.normalText("${entry.key}: ${entry.value}"));
      }

      var row = Padding(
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
              imageWidget,
              Expanded(
                flex: 3,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  title: SmashUI.titleText(field.name,
                      bold: true,
                      color: FemColors.mainDecorations,
                      textAlign: TextAlign.center),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SmashUI.normalText("Current cultivation: $culti"),
                      SmashUI.normalText("Soil type: ${field.soil}"),
                    ],
                  ),
                ),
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
                            builder: (context) =>
                                FieldDataPage(farmId: farmId, field: field)));
                  },
                  icon: const Icon(MdiIcons.play))
            ],
          ),
        ),
      );
      rows.add(row);
    }
    return rows;
  }
}
