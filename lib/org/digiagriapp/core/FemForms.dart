import 'dart:async';
import 'dart:convert';

import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart' hide Form;
import 'package:geolocator/geolocator.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:smashlibs/smashlibs.dart';

/// The holder of form names, i.e. those that are sure
/// to be found in the form API of the server to be
/// used for UI generation.
class FemFormNames {
  static final FIELDS = "Field";
  static final FIELDS_LIST = "Field_list";
  static final PLANTS = "Plant";
  static final PLANTS_LIST = "Plant_list";
  static final ROWS = "Row";
  static final ROWS_LIST = "Row_list";
  static final SUBFIELD = "SubField";
  static final SUBFIELD_LIST = "SubField_list";
  static final MACHINERYS = "Machinery";
  static final MATERIAL = "Material";
  static final OPERATION = "Operation";
  static final TREATMENT = "Treatment";
  static final IRRIGATION = "Irrigation";
  static final EVIDENCES = "Evidence";
}

/// a map keeping reference between form name and icon
///
/// TODO update them as they are created
Map FEM_ICONS = {
  FemFormNames.FIELDS: MdiIcons.landFields,
  "Map View": MdiIcons.mapLegend,
  "Sampling": MdiIcons.binoculars,
  "Images": MdiIcons.image,
  FemFormNames.MACHINERYS: MdiIcons.tractorVariant,
  "Info": MdiIcons.informationVariant,
  "Charts": MdiIcons.chartBarStacked,
  FemFormNames.ROWS: MdiIcons.landRowsHorizontal,
  FemFormNames.MATERIAL: MdiIcons.sprout,
  FemFormNames.IRRIGATION: MdiIcons.waterPump,
  FemFormNames.PLANTS: MdiIcons.tree,
  FemFormNames.SUBFIELD: MdiIcons.landPlots,
  FemFormNames.OPERATION: MdiIcons.cog,
  FemFormNames.TREATMENT: MdiIcons.spray,
  FemFormNames.EVIDENCES: MdiIcons.microscope,
};

/// a map keeping reference between form name and tab name
///
/// TODO update them as they are created
Map FEM_TABNAMES = {
  FemFormNames.FIELDS: "Fields list",
  "Map View": "Map View",
  "Sampling": "Sampling",
  "Images": "Images",
  FemFormNames.MACHINERYS: "Machines",
  "Info": "Info",
  "Charts": "Charts",
  FemFormNames.ROWS: "Rows",
  FemFormNames.MATERIAL: "Materials",
  FemFormNames.IRRIGATION: "Irrigations",
  FemFormNames.PLANTS: "Plants",
  FemFormNames.SUBFIELD: "Subfields",
  FemFormNames.OPERATION: "Operations",
  FemFormNames.TREATMENT: "Treatments",
  FemFormNames.EVIDENCES: "Evidences",
};

class FemForm {
  String _name;
  String _json;

  static final String PREF_PATTERN = "key_forms_";
  static final String FORM_NAMES_LIST = "key_forms_names_list";

  FemForm(this._name, this._json);

  String get name => _name;
  String get json => _json;

  Map<String, dynamic> getMap() {
    return jsonDecode(_json);
  }

  static Future<void> saveForms(List<FemForm> forms) async {
    // first remove existing
    var namesList = await GpPreferences().getStringList(FORM_NAMES_LIST, []);
    for (var name in namesList!) {
      var key = PREF_PATTERN + name;
      await GpPreferences().remove(key);
    }
    await GpPreferences().remove(FORM_NAMES_LIST);

    // then add new ones
    var names = <String>[];
    for (var form in forms) {
      var key = PREF_PATTERN + form.name;
      names.add(key);
      await GpPreferences().setString(key, form.json);
    }
    await GpPreferences().setStringList(FORM_NAMES_LIST, names);

    TagsManager().reset();
  }

  static String? getFormByName(String name) {
    var namesList = GpPreferences().getStringListSync(FORM_NAMES_LIST, []);
    var fullPrefsName = PREF_PATTERN + name;
    if (namesList!.contains(fullPrefsName)) {
      var formJson = GpPreferences().getStringSync(fullPrefsName);
      return formJson;
    }
    throw Exception("No form for name '${name}' available.");
  }
}

class FemFormHelper extends AFormhelper {
  late Map<String, dynamic> sectionMap;

  // the data used to fill the form and that
  // need to be sent back with the changed data
  late Map<String, dynamic> _dataUsed;

  FemFormHelper(String formName) {
    var formJsonString = FemForm.getFormByName(formName);
    TagsManager().reset();
    TagsManager().readTags(tagsString: formJsonString);
    var sectionsMap = TagsManager().getSectionsMap();
    sectionMap = sectionsMap.values.first;
  }

  @override
  Widget getFormTitleWidget() {
    return SmashUI.titleText("Test form");
  }

  @override
  int getId() {
    return 1;
  }

  @override
  getPosition() {
    return null;
  }

  /// Get the section map.
  ///
  /// The map is read every tiome it is needed, sicne it will be the container
  /// for the data and needs to be updated.
  ///
  /// The call of this method, sets the current sectiondata
  @override
  Map<String, dynamic> getSectionMap() {
    return sectionMap;
  }

  @override
  String getSectionName() {
    return sectionMap['sectionname'];
  }

  @override
  Future<List<Widget>> getThumbnailsFromDb(BuildContext context,
      Map<String, dynamic> itemsMap, List<String> imageSplit) {
    // TODO: implement getThumbnailsFromDb
    throw UnimplementedError();
  }

  @override
  bool hasForm() {
    return true;
  }

  @override
  Future<bool> init() async {
    return Future.value(true);
  }

  @override
  Future<void> onSaveFunction(BuildContext context) async {}

  @override
  Future<String?> takePictureForForms(
      BuildContext context, bool fromGallery, List<String> imageSplit) {
    // TODO: implement takePictureForForms
    throw UnimplementedError();
  }

  @override
  Future<String?> takeSketchForForms(
      BuildContext context, List<String> imageSplit) {
    // TODO: implement takeSketchForForms
    throw UnimplementedError();
  }

  dynamic getGeometry() {
    var formNames = TagsManager.getFormNames4Section(sectionMap);
    for (var formName in formNames) {
      var form = TagsManager.getForm4Name(formName, sectionMap);
      if (form != null) {
        var formItems = TagsManager.getFormItems(form);
        int length = formItems.length;

        for (int i = 0; i < length; i++) {
          Map<String, dynamic> itemObject = formItems[i];
          if (itemObject.containsKey(TAG_KEY)) {
            String objKey = itemObject[TAG_KEY].trim();
            if (objKey == "geom") {
              // TODO change after the type geometry has been added to the libs
              return itemObject[TAG_VALUE];
            }
          }
        }
      }
    }
    return null;
  }
}
