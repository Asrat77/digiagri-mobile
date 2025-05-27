import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/FemForms.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/GenericFormView.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/CenterableMap.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/SubfieldPage.dart';
import 'package:dart_jts/dart_jts.dart' as JTS;
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';

void checkNull(Map<String, dynamic> dataMap, dynamic field) {
  List<String> fieldList;
  if (field is List) {
    fieldList = field.map((e) => e.toString()).toList();
  } else {
    fieldList = [field.toString()];
  }
  for (var field in fieldList) {
    var data = dataMap[field];
    if (data != null) {
      if (data is int && data == -1) {
        dataMap[field] = null;
      }
      if (data is String && data == "") {
        dataMap[field] = null;
      }
    }
  }
}

void convertToIntList(Map<String, dynamic> dataMap, String field) {
  var data = dataMap[field];
  if (data != null) {
    if (data is String) {
      List<int> intList;
      if (data.isEmpty) {
        intList = [];
      } else {
        intList = data.split(";").map((e) => int.parse(e)).toList();
        intList.removeWhere((e) => e == -1);
      }
      dataMap[field] = intList;
    } else if (data is int && data == -1) {
      dataMap[field] = [];
    } else if (data is int) {
      dataMap[field] = [data];
    }
  } else {
    dataMap[field] = [];
  }
}

void convertMaterial(Map<String, dynamic> dataMap) {
  checkNull(dataMap, [
    "end_date",
    "spacing",
    "system",
    "form",
    "status",
    "clone",
    "rootstock",
    "rootstock_clone",
    "nursery",
    "creation_type",
    "supplier"
  ]);
  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
}

void convertField(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["soil", "management", "end_date", "note"]);
}

void convertPlant(Map<String, dynamic> dataMap) {
  checkNull(
      dataMap, ["row", "subfield", "position", "block", "tag", "note", "name"]);
}

void convertRow(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["subfield", "note"]);
}

void convertMachinery(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["capacity", "uid", "year", "model", "capacity"]);
}

void convertOperation(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["machinery", "note"]);

  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
}

void convertTreatment(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["adversity", "machinery", "note"]);
  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
  convertToIntList(dataMap, "products");
}

void convertIrrigation(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["unit", "value"]);

  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "openings");
}

void convertFarm(Map<String, dynamic> dataMap) {
  checkNull(dataMap, [
    "municipality",
    "users",
    "address",
    "website",
    "email",
    "phone",
    "image",
    "short_code",
    "ref",
    "region",
    "postal_code",
    "municipality"
  ]);

  convertToIntList(dataMap, "users");
  convertToIntList(dataMap, "type");
}

void convertSubfield(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["management", "note", "end_date"]);
}

void convertExperiment(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["year_type", "start_date", "end_date"]);
  convertToIntList(dataMap, "typee");
  convertToIntList(dataMap, "user");
  convertToIntList(dataMap, "thesis");
  convertToIntList(dataMap, "farm");
  convertToIntList(dataMap, "field");
}

void convertThesisPlant(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["block", "start_date", "end_date"]);
}

void convertObservation(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["note", "observer", "adversity", "status"]);

  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
}

void convertMeasure(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["note", "integrity", "observer"]);

  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
}

Color getColorForCriteria(
    String criteriaValue, Map<String, Color> criteriaColorMap) {
  if (!criteriaColorMap.containsKey(criteriaValue)) {
    final hash = criteriaValue.hashCode;
    Color color =
        Color((hash & 0x00FFFFFF) | 0xFF000000); // Base color from hash

    int r = color.red;
    int g = color.green;
    int b = color.blue;

    // Check if the color is "too red" (high R, low G, low B)
    bool isTooRed = r > 200 && g < 100 && b < 100;
    // Check if the color is "too green" (high G, low R, low B)
    bool isTooGreen = g > 200 && r < 100 && b < 100;

    if (isTooRed) {
      // Remap to a bluish/purplish color
      // Ensure low red and green, high blue
      int newR = (hash % 100); // 0-99
      int newG = ((hash >> 4) % 100); // 0-99
      int newB = 155 + ((hash >> 8) % 100); // 155-254
      color = Color.fromARGB(255, newR, newG, newB);
    } else if (isTooGreen) {
      // Remap to an orangish/yellowish color
      // Ensure high red, mid green, low blue
      int newR = 155 + ((hash >> 8) % 100); // 155-254
      int newG = 100 + (hash % 100); // 100-199
      int newB = ((hash >> 4) % 100); // 0-99
      color = Color.fromARGB(255, newR, newG, newB);
    }
    criteriaColorMap[criteriaValue] = color.withOpacity(1.0);
  }
  return criteriaColorMap[criteriaValue]!;
}
