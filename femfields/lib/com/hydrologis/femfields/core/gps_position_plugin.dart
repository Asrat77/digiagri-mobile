/*
 * Copyright (c) 2019-2020. Antonello Andrea (www.hydrologis.com). All rights reserved.
 * Use of this source code is governed by a GPL3 license that can be
 * found in the LICENSE file.
 */
import 'dart:async';

import 'package:femfields/com/hydrologis/femfields/core/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:provider/provider.dart';

/// Plugin to show the current GPS position
class GpsPositionPlugin implements MapPlugin {
  @override
  Widget createLayer(
      LayerOptions options, MapState mapState, Stream<void> stream) {
    if (options is GpsPositionPluginOption) {
      return GpsPositionLayer(options, mapState, stream);
    }
    throw Exception('Unknown options type for GpsPositionPlugin: $options');
  }

  @override
  bool supportsLayer(LayerOptions options) {
    return options is GpsPositionPluginOption;
  }
}

/// Options class to define the marker configuration.
class GpsPositionPluginOption extends LayerOptions {
  Color markerColor;
  Color markerColorStale;
  double markerSize;

  GpsPositionPluginOption({
    this.markerColor = Colors.black,
    this.markerColorStale = Colors.grey,
    this.markerSize = 30,
  });
}

/// The gps position layer with the rendeing and refresh logic.
class GpsPositionLayer extends StatelessWidget {
  final GpsPositionPluginOption gpsPositionLayerOpts;
  final MapState map;
  final Stream<void> stream;

  const GpsPositionLayer(this.gpsPositionLayerOpts, this.map, this.stream,
      {Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    FemGpsState gpsState = Provider.of<FemGpsState>(context, listen: false);

    return CustomPaint(
      painter: CurrentGpsPositionPainter(gpsPositionLayerOpts, gpsState, map),
    );
  }
}

/// A custom painter to draw the gps position.
class CurrentGpsPositionPainter extends CustomPainter {
  MapState map;
  FemGpsState gpsState;
  GpsPositionPluginOption gpsPositionLayerOpts;
  Paint paintStrokeWhite = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  Paint paintFillWhite = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;
  Paint paintStrokeBlack = Paint()
    ..color = Colors.black
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  Paint paintFillBlack = Paint()
    ..color = Colors.black
    ..style = PaintingStyle.fill;

  CurrentGpsPositionPainter(this.gpsPositionLayerOpts, this.gpsState, this.map)
      : super(repaint: gpsState);

  @override
  void paint(Canvas canvas, Size size) {
    var pos = gpsState.lastPosition;
    if (pos != null) {
      LatLng mainPosLL = LatLng(pos.latitude, pos.longitude);
      var bounds = map.getBounds();
      if (!bounds.contains(mainPosLL)) {
        return;
      }

      Color color;
      Paint paintStroke;
      Paint paintFill;
      if (gpsState.hasFix()) {
        color = gpsPositionLayerOpts.markerColor;
        paintStroke = paintStrokeWhite;
        paintFill = paintFillWhite;
      } else {
        color = gpsPositionLayerOpts.markerColorStale;
        paintStroke = paintStrokeWhite;
        paintFill = paintFillWhite;
      }

      CustomPoint pixelOrigin = map.getPixelOrigin();
      var radius = gpsPositionLayerOpts.markerSize / 2;

      CustomPoint mainPosPixel = map.project(mainPosLL);
      double mainCenterX = (mainPosPixel.x - pixelOrigin.x).toDouble();
      double mainCenterY = (mainPosPixel.y - pixelOrigin.y).toDouble();

      canvas.drawCircle(
          Offset(mainCenterX, mainCenterY), radius * 0.7, paintStroke);
      canvas.drawCircle(
          Offset(mainCenterX, mainCenterY), radius * 0.3, paintFill);

      var paintStrokeOver = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      var paintFillOver = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
          Offset(mainCenterX, mainCenterY), radius * 0.7, paintStrokeOver);
      canvas.drawCircle(
          Offset(mainCenterX, mainCenterY), radius * 0.2, paintFillOver);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}
