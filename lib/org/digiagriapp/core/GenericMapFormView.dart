import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
import 'package:digiagriapp/org/digiagriapp/core/gps_position_plugin.dart';
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:geojson_vi/geojson_vi.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

import 'DataFunctions.dart';

class GenericMapFormView extends StatefulWidget {
  final String dataTypeName;
  final String title;
  final int id;
  final bool canEdit;
  final bool editMode;
  final bool doScaffold;
  GenericMapFormView(this.dataTypeName, this.id,
      {Key? key,
      this.title = "",
      this.canEdit = true,
      this.editMode = false,
      this.doScaffold = true})
      : super(key: key);

  @override
  State<GenericMapFormView> createState() =>
      _GenericMapFormViewState(dataTypeName, editMode);
}

class _GenericMapFormViewState extends State<GenericMapFormView> {
  bool _editMode;
  String _dataTypeName;
  Key _refreshKey = UniqueKey();

  late FemFormHelper formHelper;
  var _data;

  _GenericMapFormViewState(this._dataTypeName, this._editMode) {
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
            // print("EXITING DATA");
            // print(_data);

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
    if (widget.doScaffold) {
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
    } else {
      return mainWidget;
    }
  }

  Future<Widget> getData() async {
    var dataFunction =
        DataFunctions.DATA_RETRIEVER_FUNCTION[widget.dataTypeName];
    if (dataFunction == null) {
      return SmashUI.errorWidget(
          "No data function available for type: ${widget.dataTypeName}.");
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
        // print("ENTERING DATA");
        // print(_data);
      }
    }

    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    var femApi = projectState.getFemApi();
    var token = await femApi!.getToken();
    FormsNetworkSupporter().addHeader("Authorization", "TOKEN ${token}");

    formHelper.setData(_data);

    PresentationMode presentationMode = PresentationMode();
    if (_editMode) {
      presentationMode.isReadOnly = false;
      presentationMode.doIgnoreEmpties = false;
    } else {
      presentationMode.isReadOnly = true;
      presentationMode.doIgnoreEmpties = true;
    }
    presentationMode.detailMode = DetailMode.NORMAL;
    presentationMode.labelTextColor = FemColors.mainDecorationsDarker;
    presentationMode.doValueBold = false;
    presentationMode.doLabelBold = true;

    var geometryJson = formHelper.getGeometry();
    if (geometryJson != null && geometryJson.isNotEmpty) {
      var wsen = [];
      var geomLayer = getGeometryLayer(geometryJson, wsen);
      var d = 0.001;

      var backgroundMap = await FemMaps.getMapFromPreferences();

      var fmap = SmashMapWidget();
      fmap.setInitParameters(
        initBounds: JTS.Envelope.fromCoordinates(
            JTS.Coordinate(wsen[0] - d, wsen[1] - d),
            JTS.Coordinate(wsen[2] + d, wsen[3] + d)),
      );
      fmap.addPostLayer(backgroundMap);
      if (geomLayer != null) fmap.addPostLayer(geomLayer);
      fmap.addPostLayer(GpsPositionLayer());

      // ffmap.setTapHandlers(
      //   handleTap: (ll, zoom) async {
      //     await GeometryEditManager().onMapTap(context, ll);
      //   },
      //   handleLongTap: (ll, zoom) {
      //     GeometryEditManager().onMapLongTap(context, ll, zoom.round());
      //   },
      // );

      // ffmap.setOnPositionChanged((newPosition, hasGest) {
      //   mapState.setLastPositionQuiet(
      //       LatLngExt.fromLatLng(newPosition.center!).toCoordinate(),
      //       newPosition.zoom!);
      // });

      // var fmap = FlutterMap(
      //   mapController: mapController,
      //   options: MapOptions(
      //       bounds: LatLngBounds(LatLng(wsen[1] - d, wsen[0] - d),
      //           LatLng(wsen[3] + d, wsen[2] + d)),
      //       plugins: [
      //         GpsPositionPlugin(),
      //       ]),
      //   layers: [
      //     backgroundMap,
      //     if (geomLayer != null) geomLayer,
      //     GpsPositionPluginOption(),
      //   ],
      // );

      return Row(
        children: [
          Expanded(
            flex: 1,
            child: fmap,
          ),
          Expanded(
              flex: 1,
              child: MasterDetailPage(formHelper,
                  doScaffold: false, presentationMode: presentationMode))
        ],
      );
    } else {
      return MasterDetailPage(
        formHelper,
        doScaffold: false,
        presentationMode: presentationMode,
      );
    }
  }

  Widget? getGeometryLayer(String geometryJson, List wsen) {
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
          color: FemColors.mainDecorationsDarker,
        )),
      );
      return MarkerLayer(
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
        color: FemColors.mainSelection,
        strokeWidth: 5,
        //borderColor: FemColors.mainSelection,
        //borderStrokeWidth: 5,
      );
      polylines.add(line);

      return PolylineLayer(polylines: polylines);
    } else if (geometryJson.contains("Polygon")) {
      geom = GeoJSONPolygon.fromJSON(geometryJson);
      if (geom.bbox != null) {
        for (var i in geom.bbox!) {
          wsen.add(i);
        }
      }
      List<Polygon> polygons = [];
      List<List<List<double>>> coordinates = geom.coordinates;
      List<List<List<double>>> polygonsList = coordinates;
      for (List<List<double>> polygonCoords in polygonsList) {
        var pointsList = polygonCoords
            .map((coords) => LatLng(coords[1], coords[0]))
            .toList();
        final poly = Polygon(
          points: pointsList,
          color: FemColors.mainDanger,
          borderColor: FemColors.mainDanger,
          borderStrokeWidth: 5,
        );
        polygons.add(poly);
      }
      return PolygonLayer(
        polygons: polygons,
      );
    }
    return null;
  }
}
