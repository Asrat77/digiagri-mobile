import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/chart_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FieldChartsViewAction extends AbstractToolbarAction {
  List<ChartData>? dataList;
  List<ChartData>? remoteList;

  @override
  bool canAddNew() {
    return false;
  }

  @override
  String getName(BuildContext context) {
    return AppLocalizations.of(context)!.charts;
  }

  String getFemTabName() {
    return "Charts";
  }

  @override
  Widget getViewWidget(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.connectionState == ConnectionState.waiting ||
            projectSnap.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getCharts(context, projectState, selectionState.farm.id!,
          selectionState.field!),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getCharts(BuildContext context, FemProjectState projectState,
      int farmId, Field field) async {
    var _isLandscape = ScreenUtilities.isLandscape(context);

    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    int? chartDays = GpPreferences().getIntSync(FemApi.CHART_DAYS_NUMBER, 7);

    if (dataList == null || dataList!.isEmpty) {
      dataList = await femApi.getFieldData(farmId, field.id, day: chartDays);
    }
    if (remoteList == null || remoteList!.isEmpty) {
      remoteList = await femApi.getFieldRemoteChar(farmId, field.id);
    }

    List<Widget> chartWidgets = [];
    bool? allCharts =
        await GpPreferences().getBoolean(FemApi.APP_ALL_CHARTS, false);

    if (dataList!.isNotEmpty) {
      List<ChartWidget> charts = [];
      int chartId = 0;

      if (allCharts!) {
        for (var chartData in dataList!) {
          var chartCont = ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          );

          if (_isLandscape) {
            charts.add(chartCont);
            if (charts.length == 2) {
              chartWidgets.add(Row(
                children: charts,
              ));
              charts = [];
            }
          } else {
            chartWidgets.add(chartCont);
          }
        }

        for (var chartData in remoteList!) {
          var chartCont = ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          );

          if (_isLandscape) {
            charts.add(chartCont);
            if (charts.length == 2) {
              chartWidgets.add(Row(
                children: charts,
              ));
              charts = [];
            }
          } else {
            chartWidgets.add(chartCont);
          }
        }
        if (charts.isNotEmpty) {
          chartWidgets.add(Row(
            children: charts,
          ));
          charts = [];
        }
      } else {
        for (var chartData in dataList!) {
          charts.add(ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          ));
        }
        for (var chartData in remoteList!) {
          charts.add(ChartWidget(
            chartData,
            key: ValueKey(chartId++),
          ));
        }
        if (charts.isNotEmpty) {
          chartWidgets = [SelectChartWidget(charts)];
        }
      }

      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: chartWidgets,
        ),
      );
    } else {
      return Center(
          child:
              SmashUI.titleText(AppLocalizations.of(context)!.noDataAvailable));
    }
  }
}
