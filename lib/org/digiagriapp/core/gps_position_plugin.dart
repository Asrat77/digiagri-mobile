/*
 * Copyright (c) 2019-2020. Antonello Andrea (www.hydrologis.com). All rights reserved.
 * Use of this source code is governed by a GPL3 license that can be
 * found in the LICENSE file.
 */
import 'package:digiagriapp/org/digiagriapp/core/models.dart';
import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/plugin_api.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:provider/provider.dart';

/// The gps position layer with the rendeing and refresh logic.
class GpsPositionLayer extends StatelessWidget {
  final Color markerColor;
  final Color markerColorStale;
  Color? markerColorLogging;
  final double markerSize;
  GpsPositionLayer({
    this.markerColor = Colors.black,
    this.markerColorStale = Colors.grey,
    this.markerColorLogging,
    this.markerSize = 10,
  }) : super(key: ValueKey("SMASH_GPSPOSITIONLAYER")) {
    markerColorLogging ??= FemColors.gpsLogging;
  }

  @override
  Widget build(BuildContext context) {
    FemGpsState gpsState = Provider.of<FemGpsState>(context, listen: false);
    var map = FlutterMapState.maybeOf(context)!;

    return CustomPaint(
      painter: CurrentGpsPositionPainter(markerColor, markerColorStale,
          markerColorLogging, markerSize, gpsState, map),
    );
  }
}

/// A custom painter to draw the gps position.
class CurrentGpsPositionPainter extends CustomPainter {
  FlutterMapState map;
  Color markerColor;
  Color markerColorStale;
  Color? markerColorLogging;
  double markerSize;
  FemGpsState gpsState;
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

  CurrentGpsPositionPainter(this.markerColor, this.markerColorStale,
      this.markerColorLogging, this.markerSize, this.gpsState, this.map)
      : super(repaint: gpsState);

  @override
  void paint(Canvas canvas, Size size) {
    var pos = gpsState.lastPosition;
    if (pos != null) {
      LatLng mainPosLL = LatLng(pos.latitude, pos.longitude);
      var bounds = map.bounds;
      if (!bounds.contains(mainPosLL)) {
        return;
      }

      Color color;
      Paint paintStroke;
      Paint paintFill;
      if (gpsState.hasFix()) {
        color = markerColor;
        paintStroke = paintStrokeWhite;
        paintFill = paintFillWhite;
      } else {
        color = markerColorStale;
        paintStroke = paintStrokeWhite;
        paintFill = paintFillWhite;
      }

      CustomPoint pixelOrigin = map.pixelOrigin;
      var radius = markerSize / 2;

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
