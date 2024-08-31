import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Page that shows the field data.
///
/// This includes the map and info parts and the charts available from the
/// downloaded data.
class MaterialDataPage extends StatefulWidget {
  const MaterialDataPage(
    this.farmId,
    this.field,
    this.materialId, {
    Key? key,
    this.plant,
    this.row,
    //questo dovrebbe essere opzionale
  }) : super(key: key);
  final int farmId;
  final Field field;
  final int materialId;
  final FieldPlant? plant;
  final FieldRow? row;

  @override
  State<MaterialDataPage> createState() => _MaterialDataPageState();
}

class _MaterialDataPageState extends State<MaterialDataPage> {
  late bool _isLandscape;
  List<ChartData>? dataList;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    _isLandscape = !ScreenUtilities.isPortrait(context);

    Widget? mainWidget;
    if (projectState.getToken() == null) {
      mainWidget = Center(
        child: SmashUI.errorWidget(AppLocalizations.of(context)!
            .pleaseLoginToTheServerInTheSettingsPageToUseTheApp),
      );
    } else {
      mainWidget = FutureBuilder(
        builder: (context, projectSnap) {
          if (projectSnap.hasError) {
            return SmashUI.errorWidget(projectSnap.error.toString());
          } else if (projectSnap.connectionState == ConnectionState.none ||
              projectSnap.data == null) {
            return SmashCircularProgress(
                label:
                    AppLocalizations.of(context)!.unableToConnectToTheServer);
          }

          Widget widget = projectSnap.data! as Widget;

          return SingleChildScrollView(
            child: widget,
          );
        },
        future: _getMaterialData(
          context,
          projectState,
          widget.farmId,
          widget.field,
          widget.materialId,
          widget.row,
          widget.plant,
        ),
      );
    }
    var title = "Material for ";
    if (widget.plant != null) {
      title += "plant ${widget.plant?.name}";
    } else if (widget.row != null) {
      title += "row ${widget.row?.name}";
    } else {
      title += "field ${widget.field.name}";
    }
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText(title,
              bold: true, color: FemColors.mainBackground),
        ),
      ),
      body: mainWidget,
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getMaterialData(
      BuildContext context,
      FemProjectState projectState,
      int farmId,
      Field field,
      int materialId,
      FieldRow? row,
      FieldPlant? plant) async {
    List<Widget> widgets = [];
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    List<MaterialData> material = await femApi.getMaterials(farmId, field.id,
        materialId: materialId, rowId: row?.id, plantId: plant?.id);
    // widgets.add(Padding(
    //   padding: const EdgeInsets.all(15.0),
    //   child: FemUI.getTitle("Plant: ${plant?.name} (${plant?.id})"),
    // ));
    if (material.length > 1) {
      return SmashUI.errorWidget(
          "Problem to get info for cultivation $materialId");
    }
    var cultivar = material[0];

    var infoList = [
      //["Parent Farm", row., MdiIcons.formatTitle],
      ["Field Name", field.name, MdiIcons.vectorPolygonVariant],
    ];
    if (row?.id != null) {
      String rowname = row!.name;
      infoList.add(['Row name', rowname, MdiIcons.vectorPolyline]);
    }
    if (plant?.id != null) {
      String plantname = plant!.name!;
      infoList.add(['Plant name', plantname, MdiIcons.vectorPoint]);
    }
    infoList
        .add(['Start of cultivation', cultivar.start, MdiIcons.calendarImport]);
    if (cultivar.end != null) {
      infoList.add(
          ['End of cultivation', cultivar.end ?? "", MdiIcons.calendarExport]);
    }

    infoList.addAll([
      ["Family", cultivar.family!, MdiIcons.nature],
      ["Genus", cultivar.genus!, MdiIcons.tree],
      ["Specie", cultivar.specie!, MdiIcons.flowerPoppy],
      ["Variety", cultivar.variety!, MdiIcons.corn],
      ["Rootstock", cultivar.rootstock ?? "", MdiIcons.sprout],
      ["Clone", cultivar.clone ?? "", MdiIcons.flowerTulip],
      ["Spacing", cultivar.spacing ?? "", MdiIcons.formatLineWeight],
      ["Form", cultivar.form ?? "", MdiIcons.formatColumns],
      ["System", cultivar.system ?? "", MdiIcons.formatListText],
      ["Status", cultivar.status ?? "", MdiIcons.heartPlus],
    ]);

    var infoTiles = infoList
        .map((e) => ListTile(
              leading: Icon(e[2] as IconData,
                  size: 50, color: FemColors.mainDecorations),
              title: FemUI.getListTileTitle(e[0] as String),
              subtitle: FemUI.getListTileText(e[1].toString()),
            ))
        .toList();

    var pad = 5.0;
    var space = 10.0;
    var width = ScreenUtilities.getWidth(context);
    width = width - pad - space;
    var height = ScreenUtilities.getHeight(context) * 0.9 - pad;

    Container? tabButtons;

    var infoCard = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: FemColors.mainDecorations, width: 2)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tabButtons != null) tabButtons,
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: infoTiles,
              ),
            ),
          ],
        ),
      ),
    );

    widgets.add(Padding(
      padding: EdgeInsets.only(top: 15, bottom: 25, left: pad, right: pad),
      child: SizedBox(
        width: width,
        height: height,
        child: infoCard,
      ),
    ));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }
}
