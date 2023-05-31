import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:digiagriapp/org/digiagriapp/api/api_connection.dart';
import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/api/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
import 'package:digiagriapp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/designs/DesignDataPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/FieldPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/ImageUploadButton.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/fields/PlantPage.dart';
import 'package:digiagriapp/org/digiagriapp/widgets/irrigationdata_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:geojson_vi/geojson_vi.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:swipe_image_gallery/swipe_image_gallery.dart';

import 'DataFunctions.dart';

class GenericFormView extends StatefulWidget {
  final String dataTypeName;
  final String title;
  final int id;
  final bool canEdit;
  final bool editMode;
  GenericFormView(this.dataTypeName, this.id,
      {Key? key, this.title = "", this.canEdit = true, this.editMode = false})
      : super(key: key);

  @override
  State<GenericFormView> createState() =>
      _GenericFormViewState(dataTypeName, editMode);
}

class _GenericFormViewState extends State<GenericFormView> {
  bool _editMode;
  String _dataTypeName;
  Key _refreshKey = UniqueKey();

  late FemFormHelper formHelper;
  var _data;

  _GenericFormViewState(this._dataTypeName, this._editMode) {
    formHelper = FemFormHelper(_dataTypeName);
  }

  @override
  Widget build(BuildContext context) {
    var mainWidget = FutureBuilder(
      future: getData(),
      // initialData: InitialData,
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasError) {
          return SmashUI.errorWidget(snapshot.error.toString());
        } else if (snapshot.connectionState == ConnectionState.none ||
            snapshot.data == null) {
          return SmashCircularProgress(label: "Loading data...");
        }

        Widget widget = snapshot.data! as Widget;

        return widget;
      },
    );

    String title = widget.title;
    if (title.isEmpty) {
      if (widget.id == -1) {
        title = "${widget.dataTypeName} - create new";
      } else {
        title = "${widget.dataTypeName} - id: ${widget.id}";
      }
    }

    var fab = null;
    var fabLoc = null;
    if (widget.canEdit) {
      fab = FloatingActionButton(
        onPressed: () async {
          _editMode = !_editMode;
          if (!_editMode) {
            // save the data
            _data = formHelper.getFormChangedData();
            _refreshKey = UniqueKey();
            print("EXITING DATA");
            print(_data);

            var uploadFunction =
                DataFunctions.DATA_UPLOAD_FUNCTION[widget.dataTypeName];
            String? error = await uploadFunction!(context, widget.id, _data);

            if (error != null) {
              SmashDialogs.showErrorDialog(context, error);
            } else {
              // trigger list reload
              FemGenericListHandler provider =
                  Provider.of<FemGenericListHandler>(context, listen: false);
              Navigator.pop(context);
              provider.reloadList();
            }
          } else {
            setState(() {});
          }
        },
        tooltip: _editMode ? 'Save' : 'Enter edit mode',
        child: _editMode
            ? const Icon(MdiIcons.contentSave)
            : const Icon(MdiIcons.pencil),
      );
      // fabLoc = FloatingActionButtonLocation.endFloat;
    }

    return Scaffold(
      key: _refreshKey,
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
          child: SmashUI.titleText(title,
              bold: true, color: FemColors.mainBackground),
        ),
      ),
      body: mainWidget,
      floatingActionButtonLocation: fabLoc,
      floatingActionButton: fab,
    );
  }

  Future<Widget> getData() async {
    var dataFunction =
        DataFunctions.DATA_RETRIEVER_FUNCTION[widget.dataTypeName];
    if (dataFunction == null) {
      return SmashUI.errorWidget(
          "No datafunction available for type: ${widget.dataTypeName}.");
    }
    if (_data == null) {
      if (widget.id == -1) {
        // new object creation
        var creatorFunction =
            DataFunctions.DATA_CREATOR_FUNCTION[widget.dataTypeName];
        _data = creatorFunction!();
        _editMode = true;
      } else {
        var dataObj = await dataFunction(context, widget.id);
        if (dataObj is Widget) {
          return dataObj;
        }
        _data = dataObj.toMap();
        print("ENTERING DATA");
        print(_data);
      }
    }

    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    var token = await femApi!.getToken();
    FormsNetworkSupporter().addHeader("Authorization", "TOKEN ${token}");

    formHelper.setData(_data);

    var geometryJson = formHelper.getGeometry();
    if (geometryJson != null && geometryJson.isNotEmpty) {
      var wsen = [];
      var geomLayer = getGeometryLayer(geometryJson, wsen);
      var d = 0.001;

      var backgroundMap = await FemMaps.getMapFromPreferences();
      var mapController = MapController();
      var fmap = FlutterMap(
        mapController: mapController,
        options: MapOptions(
            bounds: LatLngBounds(LatLng(wsen[1] - d, wsen[0] - d),
                LatLng(wsen[3] + d, wsen[2] + d)),
            plugins: [
              GpsPositionPlugin(),
            ]),
        layers: [
          backgroundMap,
          if (geomLayer != null) geomLayer,
          GpsPositionPluginOption(),
        ],
      );

      return Row(
        children: [
          Expanded(
            flex: 1,
            child: fmap,
          ),
          Expanded(
              flex: 1,
              child: MasterDetailPage(formHelper,
                  doScaffold: false, isReadOnly: !_editMode))
        ],
      );
    } else {
      return MasterDetailPage(formHelper,
          doScaffold: false, isReadOnly: !_editMode);
    }
  }

  LayerOptions? getGeometryLayer(String geometryJson, List wsen) {
    var geom;
    if (geometryJson.contains("Point")) {
      geom = GeoJSONPoint.fromJSON(geometryJson);
      if (geom.bbox != null) {
        for (var i in geom.bbox!) {
          wsen.add(i);
        }
      }
      var lat = geom.coordinates[1];
      var lon = geom.coordinates[0];
      var size = 32.0;
      var marker = Marker(
        width: size,
        height: size,
        point: new LatLng(lat, lon),
        builder: (ctx) => new Container(
            child: Icon(
          MdiIcons.tree,
          size: size,
          color: SmashColors.mainDecorationsDarker,
        )),
      );
      return MarkerLayerOptions(
        markers: [marker],
      );
    } else if (geometryJson.contains("LineString")) {
      geom = GeoJSONLineString.fromJSON(geometryJson);
      if (geom.bbox != null) {
        for (var i in geom.bbox!) {
          wsen.add(i);
        }
      }

      List<Polyline> polylines = [];
      List<List<double>> linecoords = geom.coordinates;
      var pointsList =
          linecoords.map((coords) => LatLng(coords[1], coords[0])).toList();
      final line = Polyline(
        points: pointsList,
        color: SmashColors.mainDecorationsDarker,
        strokeWidth: 5,
        borderColor: SmashColors.mainBackground,
        borderStrokeWidth: 5,
      );
      polylines.add(line);

      return PolylineLayerOptions(polylines: polylines);
    }
    return null;
  }
}
