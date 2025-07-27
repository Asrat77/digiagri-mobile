import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/DataFunctions.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/batch/PlantBatchActionBase.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

class PlantObservationBatchAction extends PlantBatchActionBase {
  final Adversity? adversity;
  const PlantObservationBatchAction(this.adversity, {Key? key})
      : super(key: key);

  @override
  PlantObservationBatchActionState createState() =>
      PlantObservationBatchActionState();
}

class PlantObservationBatchActionState
    extends PlantBatchActionBaseState<PlantObservationBatchAction> {
  @override
  Widget buildAppBarTitle() {
    return Row(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Icon(
            MdiIcons.playlistRemove,
            color: FemColors.mainBackground,
          ),
        ),
        Expanded(
            child: Text(AppLocalizations.of(context)!.addMultipleObservations)),
      ],
    );
  }

  @override
  List<Widget> buildAppBarActions() {
    List<Widget> actions = [];

    // Add toggle panel button
    actions.add(
      IconButton(
        tooltip: isSelectionPanelVisible
            ? AppLocalizations.of(context)!.toggleSelectionPanel
            : AppLocalizations.of(context)!.toggleSelectionPanel,
        onPressed: toggleSelectionPanelVisibility,
        icon: Icon(isSelectionPanelVisible
            ? MdiIcons.tableSplitCell
            : MdiIcons.viewSplitVertical),
      ),
    );

    // Add main action button only if plants are selected
    if (selectedPlants.isNotEmpty) {
      actions.add(
        IconButton(
          tooltip: AppLocalizations.of(context)!.addObservationToPlants,
          onPressed: _onAddObservationPressed,
          icon: Icon(MdiIcons.pageNext),
        ),
      );
    }

    return actions;
  }

  Future<void> _onAddObservationPressed() async {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    var formatter = DateFormat('yyyy-MM-dd HH:mm');
    var femApi = projectState.getFemApi();

    if (femApi == null) return;

    setLoading(true);
    try {
      var values = await Future.wait([
        DataFunctions.getSubfieldsFunction(context),
        DataFunctions.getRowsFunction(context),
        DataFunctions.getPlantsFunction(context),
        femApi.getUsers(selectionState.farm.id),
        GpPreferences().getString('username'),
      ]);
      if (!mounted) return;

      List<User>? users = values[3] as List<User>?;
      String? username = values[4] as String?;
      int? observerId;
      if (users != null && username != null) {
        try {
          observerId = users.firstWhere((user) => user.username == username).id;
        } catch (e) {
          print("Observer user not found: $username");
        }
      }

      final initialData = <String, dynamic>{
        "time": formatter.format(DateTime.now()),
        "plant": selectedPlants,
        "row": selectedRows,
        "field": [selectionState.field!.id],
      };

      if (selectionState.subfield?.id != null) {
        initialData['subfield'] = [selectionState.subfield!.id];
      }

      if (observerId != null) {
        initialData['observer'] = observerId;
      }

      if (widget.adversity?.id != null) {
        initialData['adversity'] = widget.adversity!.id;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GenericFormView(
            "Observation",
            -1,
            canEdit: true,
            initialData: Map<String, dynamic>.from(initialData),
            excludeKeys: [
              "time",
              "plant",
              "row",
              "field",
              "subfield",
              "observer"
            ],
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        SmashDialogs.showErrorDialog(
            context, "Error loading data: ${e.toString()}");
      }
    } finally {
      if (mounted) setLoading(false);
    }
  }
}
