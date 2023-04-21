import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';
import 'package:femfields/com/hydrologis/femfields/core/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

/// Page that shows the field data.
///
/// This includes the map and info parts and the charts available from the
/// downloaded data.
class IrrigationDataPage extends StatefulWidget {
  const IrrigationDataPage(
    this.farmId,
    this.field,
    this.irrigationId, {
    Key? key,
    this.subfield,
    this.row,
    //questo dovrebbe essere opzionale
  }) : super(key: key);
  final int farmId;
  final Field field;
  final int irrigationId;
  final SubField? subfield;
  final FieldRow? row;

  @override
  State<IrrigationDataPage> createState() => _IrrigationDataPageState();
}

class _IrrigationDataPageState extends State<IrrigationDataPage> {
  late bool _isLandscape;

  @override
  Widget build(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: true);
    _isLandscape = !ScreenUtilities.isPortrait(context);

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

          Widget widget = projectSnap.data! as Widget;

          return SingleChildScrollView(
            child: widget,
          );
        },
        future: _getIrrigationData(
          context,
          projectState,
          widget.farmId,
          widget.field,
          widget.irrigationId,
          widget.subfield,
          widget.row,
        ),
      );
    }
    var title = "Irrigation for ";
    if (widget.row != null) {
      title += "row ${widget.row?.name}";
    } else if (widget.subfield != null) {
      title += "subfield ${widget.subfield?.name}";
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
  Future<Widget> _getIrrigationData(
    BuildContext context,
    FemProjectState projectState,
    int farmId,
    Field field,
    int irrigationId,
    SubField? subfield,
    FieldRow? row,
  ) async {
    List<Widget> widgets = [];
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget("Unable to connect to the server.");
    }

    List<IrrigationData> irrigations = await femApi.getIrrigations(
        farmId, field.id,
        irrigationId: irrigationId, rowId: row?.id, subfieldId: subfield?.id);
    // widgets.add(Padding(
    //   padding: const EdgeInsets.all(15.0),
    //   child: FemUI.getTitle("Plant: ${plant?.name} (${plant?.id})"),
    // ));
    if (irrigations.length > 1) {
      return SmashUI.errorWidget(
          "Problem to get info for irrigation $irrigationId");
    } else if (irrigations.isEmpty) {
      return SmashUI.errorWidget(
          "No irrigation data available for irrigation $irrigationId");
    }

    IrrigationData irrigation = irrigations[0];

    var infoList = [
      //["Parent Farm", row., MdiIcons.formatTitle],
      ["Field Name", field.name, MdiIcons.vectorPolygonVariant],
    ];
    if (subfield?.id != null) {
      String plantname = subfield!.name;
      infoList.add(['Subfield name', plantname, MdiIcons.vectorPoint]);
    }
    if (row?.id != null) {
      String rowname = row!.name;
      infoList.add(['Row name', rowname, MdiIcons.vectorPolyline]);
    }

    infoList.add(["Irrigation type", irrigation.irriType, MdiIcons.waterPump]);

    if (irrigation.value != null) {
      String outtext;
      if (irrigation.unit != null) {
        outtext = "${irrigation.value} ${irrigation.unit}";
      } else {
        outtext = "${irrigation.value}";
      }
      infoList.add(["Quantity of water", outtext, MdiIcons.numeric]);
    }

    String outtext = "";
    for (var openingStr in irrigation.openings) {
      OpeningData opening = OpeningData()..populateFromMap(openingStr);
      if (opening.endDate == null) {
        outtext +=
            "Start date: ${opening.startDate}\nStart time: ${opening.startTime}\nEnd Time: ${opening.endTime}";
      } else {
        outtext +=
            "Start date: ${opening.startDate}\nEnd date: ${opening.endDate}\nStart time: ${opening.startTime}\nEnd time: ${opening.endTime}";
      }
      if (opening.repeat != null) {
        outtext += "\nRepeat ${opening.repeat.toLowerCase()}";
      }
      outtext += "\n\n";
    }
    infoList.add(["Openings", outtext, MdiIcons.timelineClock]);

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
