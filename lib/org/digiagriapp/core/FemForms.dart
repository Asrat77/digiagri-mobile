import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' hide Form;
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:smashlibs/smashlibs.dart';

/// The holder of form names, i.e. those that are sure
/// to be found in the form API of the server to be
/// used for UI generation.
class FemFormNames {
  static final FARMS = "Farm";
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
  static final EXPERIMENT = "Experiment";
  static final THESIS = "Thesis";
  static final THESISPLANT = "ThesisPlant";
  static final OBSERVATION = "Observation";
  static final MEASURE = "Measure";
  static final FIELDS_MAP = "Field_map";
}

/// a map keeping reference between form name and icon
///
/// TODO update them as they are created
Map FEM_ICONS = {
  FemFormNames.FIELDS: MdiIcons.landFields,
  FemFormNames.FIELDS_MAP: MdiIcons.mapLegend,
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
  FemFormNames.EXPERIMENT: MdiIcons.microscope,
  FemFormNames.THESIS: MdiIcons.group,
  FemFormNames.THESISPLANT: MdiIcons.tree,
  FemFormNames.OBSERVATION: MdiIcons.binoculars,
  FemFormNames.MEASURE: MdiIcons.rulerSquareCompass,
};

/// a map keeping reference between form name and tab name
///
/// TODO update them as they are created
Map getFemTabNames(BuildContext context) {
  return {
    FemFormNames.FIELDS: AppLocalizations.of(context)!.field,
    FemFormNames.FIELDS_MAP: AppLocalizations.of(context)!.mapView,
    "Sampling": AppLocalizations.of(context)!.sampling,
    "Images": AppLocalizations.of(context)!.images,
    FemFormNames.MACHINERYS: AppLocalizations.of(context)!.machinery,
    "Info": AppLocalizations.of(context)!.info,
    "Charts": AppLocalizations.of(context)!.charts,
    FemFormNames.ROWS: AppLocalizations.of(context)!.row,
    FemFormNames.MATERIAL: AppLocalizations.of(context)!.material,
    FemFormNames.IRRIGATION: AppLocalizations.of(context)!.irrigation,
    FemFormNames.PLANTS: AppLocalizations.of(context)!.plant,
    FemFormNames.SUBFIELD: AppLocalizations.of(context)!.subfield,
    FemFormNames.OPERATION: AppLocalizations.of(context)!.operation,
    FemFormNames.TREATMENT: AppLocalizations.of(context)!.treatment,
    FemFormNames.EXPERIMENT: AppLocalizations.of(context)!.experiment,
    FemFormNames.OBSERVATION: AppLocalizations.of(context)!.observation,
    FemFormNames.THESIS: AppLocalizations.of(context)!.thesis,
    FemFormNames.THESISPLANT: AppLocalizations.of(context)!.thesisPlant,
    FemFormNames.MEASURE: AppLocalizations.of(context)!.measure,
  };
}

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

    // TagsManager().reset();
  }

  static String? getFormByName(String name) {
    var namesList = GpPreferences().getStringListSync(FORM_NAMES_LIST, []);
    var fullPrefsName = PREF_PATTERN + name;

    if (namesList!.contains(fullPrefsName)) {
      var formJson = GpPreferences().getStringSync(fullPrefsName);
      return formJson;
    }
    return null;
  }
}

class FemFormHelper extends AFormhelper {
  late SmashSection section;
  bool exclude = false;
  List<String>? excludeKeys;

  // the data used to fill the form and that
  // need to be sent back with the changed data
  late Map<String, dynamic> _dataUsed;

  FemFormHelper(String formName,
      {bool exclude = false, List<String>? excludeKeys}) {
    if (formName == FemFormNames.FIELDS_MAP) {
      formName = FemFormNames.FIELDS;
    }
    var formJsonString = FemForm.getFormByName(formName);
    this.exclude = exclude;
    this.excludeKeys = excludeKeys;
    if (formJsonString == null) {
      throw Exception(
          "No form for name '${formName}' available. Please log in and sync forms.");
    }

    var tm = TagsManager();
    tm.readTags(tagsString: formJsonString);
    section = tm.getTags().getSections()[0];
  }

  @override
  SmashSection getSection() {
    return section;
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

  @override
  String getSectionName() {
    return section.sectionName ?? "unknown section name";
  }

  @override
  Future<List<Widget>> getThumbnailsFromDb(
      BuildContext context, SmashFormItem formItem, List<String> imageSplit) {
    return Future.value([]);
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
    var forms = section.getForms();
    for (var form in forms) {
      var formItems = form.getFormItems();
      for (SmashFormItem formItem in formItems) {
        if (formItem.isGeometric) {
          return formItem.value;
        }
      }
    }
    return null;
  }

  // List<String>? getHideFormItems(List<String> inp) {
  //   return inp;
  // }
  @override
  List<String>? getHideFormItems() {
    List<String> output = [];
    var forms = section.getForms();
    List combos = [
      "intcombo",
      "stringcombo",
      "multiintcombo",
      "multistringcombo",
    ];
    for (var form in forms) {
      var formItems = form.getFormItems();
      for (SmashFormItem formItem in formItems) {
        if (exclude) {
          if (combos.contains(formItem.type)) {
            if (formItem.value.toString() != "-99999" && formItem.value != "") {
              output.add(formItem.key);
            }
          } else {
            if (formItem.value != "") {
              output.add(formItem.key);
            }
          }
        }
        if (excludeKeys != null) {
          if (excludeKeys!.contains(formItem.key)) {
            output.add(formItem.key);
          }
        }
      }
    }

    return output;
  }
}
