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

class PlantOperationBatchAction extends PlantBatchActionBase {
  final OperationType? operationType;
  const PlantOperationBatchAction(this.operationType, {Key? key})
      : super(key: key);

  @override
  PlantOperationBatchActionState createState() =>
      PlantOperationBatchActionState();
}

class PlantOperationBatchActionState
    extends PlantBatchActionBaseState<PlantOperationBatchAction> {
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
            child: Text(AppLocalizations.of(context)!.addMultipleOperations)),
      ],
    );
  }

  @override
  List<Widget> buildAppBarActions() {
    List<Widget> actions = [];

    // Add toggle panel button
    actions.add(
      IconButton(
        tooltip: AppLocalizations.of(context)!.toggleSelectionPanel,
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
          tooltip: AppLocalizations.of(context)!.addOperationToPlants,
          onPressed: _onAddOperationPressed,
          icon: Icon(MdiIcons.pageNext),
        ),
      );
    }

    return actions;
  }

  Future<void> _onAddOperationPressed() async {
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
        "date": formatter.format(DateTime.now()).split(" ")[0],
        "plant": selectedPlants,
        "row": selectedRows,
        "field": [selectionState.field!.id],
      };

      if (selectionState.subfield?.id != null) {
        initialData['subfield'] = [selectionState.subfield!.id];
      }

      if (observerId != null) {
        initialData['user'] = observerId;
      }

      if (widget.operationType?.id != null) {
        initialData['typee'] = widget.operationType!.id;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GenericFormView(
            "Operation",
            -1,
            canEdit: true,
            initialData: initialData,
            excludeKeys: ["date", "plant", "row", "field", "subfield", "user"],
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
