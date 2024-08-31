import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:smashlibs/smashlibs.dart';

class SamplingViewAction extends AbstractToolbarAction {
  @override
  String getName(
    BuildContext context,
  ) {
    return AppLocalizations.of(context)!.sampling;
  }

  String getFemTabName() {
    return "Sampling";
  }

  @override
  bool canAddNew() {
    return false;
  }

  @override
  Widget getViewWidget(BuildContext context) {
    return Center(
        child:
            SmashUI.titleText("TODO", bold: true, textAlign: TextAlign.center));
  }
}
