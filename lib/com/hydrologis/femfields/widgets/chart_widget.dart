import 'dart:math';

import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';
import 'package:femfields/com/hydrologis/femfields/utils/utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';

/// A widget that loads data into a single chart.
///
/// [chartData] is supposed to have the following attributes:
/// * a title
/// * a color
/// * a unit
/// * a list of data pairs
///
class ChartWidget extends StatefulWidget {
  final ChartData chartData;

  const ChartWidget(this.chartData, {Key? key}) : super(key: key);

  @override
  State<ChartWidget> createState() => _ChartWidgetState();
}

class _ChartWidgetState extends State<ChartWidget> {
  var daysMap = {};
  var timesMap = {};
  late double touchedValue;
  var minX = double.infinity;
  var maxX = double.negativeInfinity;
  var minY = double.infinity;
  var maxY = double.negativeInfinity;
  late String title;
  late String subtitle;
  List<FlSpot> flSpots = [];
  late double intervalY;
  late double intervalX;
  late ColorExt chartColor;

  @override
  void initState() {
    touchedValue = -1;

    title = "${widget.chartData.title} [${widget.chartData.unit}]";

    chartColor = ColorExt(widget.chartData.color);

    List<dynamic> xyList = widget.chartData.data;

    daysMap = {};
    timesMap = {};
    var index = 0.0;

    for (var xy in xyList) {
      var split = xy[0].toString().split(" ");
      String day = split[0];
      daysMap[index] = day;
      String time = split[1];
      var dotIndex = time.indexOf(".");
      if (dotIndex > 0) {
        time = time.substring(0, dotIndex);
      }
      timesMap[index] = time;

      double v = xy[1];
      minY = min(minY, v);
      maxY = max(maxY, v);
      minX = min(minX, index);
      maxX = max(maxX, index);
      flSpots.add(FlSpot(index, v));
      index++;
    }

    if (daysMap.length == 1) {
      subtitle = "${daysMap.values.first}";
    } else {
      subtitle = "from ${daysMap.values.first} to ${daysMap.values.last}";
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var deltaY = (maxY - minY) / 30.0;
    double gridInterval = (maxY - minY) / 10;

    var pad = 5;
    var halfWidth = ScreenUtilities.getWidth(context) / 2 - pad;
    var width = ScreenUtilities.getWidth(context) - pad;
    var height = ScreenUtilities.getHeight(context) * 4 / 5 - pad;
    var isLandscape = !ScreenUtilities.isPortrait(context);
    var maxLabelsY = 10;
    var maxLabelsX = 5;
    if (isLandscape) {
      if (height > FemUI.MAX_DETAILPAGE_PANELS_HEIGHT) {
        height = FemUI.MAX_DETAILPAGE_PANELS_HEIGHT;
      }
    } else {
      maxLabelsX = 4;
      height = width * 4 / 3;
      halfWidth = width;
    }
    intervalY = ((maxY - minY) / maxLabelsY);
    if (maxY - minY > maxLabelsY) {
      intervalY = intervalY.roundToDouble();
    }
    intervalX = ((maxX - minX) / maxLabelsX);
    if (maxX - minX > maxLabelsX) {
      intervalX = intervalX.roundToDouble();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FemUI.getChartTitle(title),
        FemUI.getChartSubTitle(subtitle),
        SizedBox(
          width: halfWidth,
          height: height,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: LineChart(
              LineChartData(
                minY: minY - deltaY,
                maxY: maxY + deltaY,
                minX: minX,
                maxX: maxX,
                gridData: FlGridData(
                  // show: true,
                  drawVerticalLine: false,
                  drawHorizontalLine: true,
                  horizontalInterval: gridInterval,
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      interval: intervalX,
                      getTitlesWidget: _bottomTitleWidgets,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: intervalY,
                      getTitlesWidget: _leftTitleWidgets,
                      reservedSize: 50,
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: flSpots,
                    isCurved: false,
                    color: chartColor.withAlpha(160),
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: false,
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: chartColor.withAlpha(60),
                    ),
                  )
                ],
                lineTouchData: LineTouchData(
                    getTouchedSpotIndicator:
                        (LineChartBarData barData, List<int> spotIndexes) {
                      return spotIndexes.map((spotIndex) {
                        final spot = barData.spots[spotIndex];
                        if (spot.x == 0 || spot.x == 6) {
                          return null;
                        }
                        return TouchedSpotIndicatorData(
                          FlLine(
                              color: FemColors.mainSelection, strokeWidth: 4),
                          FlDotData(
                            getDotPainter: (spot, percent, barData, index) {
                              if (index % 2 == 0) {
                                return FlDotCirclePainter(
                                    radius: 8,
                                    color: Colors.white,
                                    strokeWidth: 5,
                                    strokeColor: FemColors.mainSelection);
                              } else {
                                return FlDotSquarePainter(
                                  size: 16,
                                  color: Colors.white,
                                  strokeWidth: 5,
                                  strokeColor: FemColors.mainSelection,
                                );
                              }
                            },
                          ),
                        );
                      }).toList();
                    },
                    touchTooltipData: LineTouchTooltipData(
                        tooltipBgColor: FemColors.mainBackground,
                        getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                          return touchedBarSpots.map((barSpot) {
                            final flSpot = barSpot;
                            // if (flSpot.x == 0 || flSpot.x == 6) {
                            //   return null;
                            // }

                            TextAlign textAlign = TextAlign.center;

                            var date = daysMap[flSpot.x].toString();
                            var time = timesMap[flSpot.x].toString();

                            return LineTooltipItem(
                              '$date $time\n',
                              TextStyle(
                                color: FemColors.mainSelection,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                              children: [
                                TextSpan(
                                  text: flSpot.y.toString(),
                                  style: TextStyle(
                                    color: FemColors.mainSelection,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 26,
                                  ),
                                ),
                              ],
                              textAlign: textAlign,
                            );
                          }).toList();
                        }),
                    touchCallback:
                        (FlTouchEvent event, LineTouchResponse? lineTouch) {
                      if (!event.isInterestedForInteractions ||
                          lineTouch == null ||
                          lineTouch.lineBarSpots == null) {
                        setState(() {
                          touchedValue = -1;
                        });
                        return;
                      }
                      final value = lineTouch.lineBarSpots![0].x;

                      if (value == 0 || value == 6) {
                        setState(() {
                          touchedValue = -1;
                        });
                        return;
                      }

                      setState(() {
                        touchedValue = value;
                      });
                    }),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Define the X Axis labels and spaces necessary.
  Widget _bottomTitleWidgets(double value, TitleMeta meta) {
    var style = TextStyle(
      color: FemColors.mainTextColorNeutral,
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );
    Widget text;

    var date = timesMap[value];
    if (value < maxX - intervalX && date != null) {
      text = Text(date, style: style);
    } else {
      text = Text('', style: style);
    }

    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 10.0,
      // angle: 3.14 / 2,
      child: text,
    );
  }

  /// Define the Y Axis labels and spaces necessary.
  Widget _leftTitleWidgets(double value, TitleMeta meta) {
    var style = TextStyle(
      color: FemColors.mainTextColorNeutral,
      fontWeight: FontWeight.bold,
      fontSize: 15,
    );
    String text = value.toStringAsFixed(value < 5 ? 2 : 0);

    if (value > minY && value < maxY) {
      return Text(text, style: style, textAlign: TextAlign.left);
    } else {
      return Text('', style: style);
    }
  }
}

class SelectChartWidget extends StatefulWidget {
  final List<ChartWidget> chartsWidgets;

  const SelectChartWidget(this.chartsWidgets, {Key? key}) : super(key: key);

  @override
  State<SelectChartWidget> createState() => _SelectChartWidgetState();
}

class _SelectChartWidgetState extends State<SelectChartWidget> {
  late ChartWidget selectedChart;
  late List<ChartWidget> chartWidgs;
  @override
  void initState() {
    selectedChart = widget.chartsWidgets[0];
    chartWidgs = widget.chartsWidgets;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child:
                  SmashUI.normalText('Choose the chart to show', bold: true)),
          Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: DropdownButton<ChartWidget>(
                value: selectedChart,
                icon: const Icon(Icons.arrow_downward),
                elevation: 16,
                style: const TextStyle(color: Colors.lightGreen),
                underline: Container(
                  height: 2,
                  color: Colors.lightGreen,
                ),
                onChanged: (ChartWidget? value) async {
                  // This is called when the user selects an item.
                  selectedChart = value!;
                  setState(() {});
                },
                items: chartWidgs
                    .map<DropdownMenuItem<ChartWidget>>((ChartWidget chart) {
                  return DropdownMenuItem<ChartWidget>(
                    value: chart,
                    child: Text(chart.chartData.title),
                  );
                }).toList(),
              ))
        ],
      ),
      selectedChart
    ]);
  }
}
