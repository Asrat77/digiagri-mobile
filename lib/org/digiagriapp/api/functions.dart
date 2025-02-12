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
    "end",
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
  checkNull(dataMap, "soil");
  checkNull(dataMap, "management");
  checkNull(dataMap, "start_date");
  checkNull(dataMap, "end_date");
}

void convertPlant(Map<String, dynamic> dataMap) {
  checkNull(dataMap, "row");
  checkNull(dataMap, "subfield");
  checkNull(dataMap, "position");
  checkNull(dataMap, "block");
  checkNull(dataMap, "tag");
}

void convertRow(Map<String, dynamic> dataMap) {
  checkNull(dataMap, "subfield");
}

void convertMachinery(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["capacity", "uid", "year"]);
}

void convertOperation(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["date", "machinery", "typee"]);

  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
}

void convertTreatment(Map<String, dynamic> dataMap) {
  checkNull(dataMap, [
    "mixture",
    "adversity",
    "machinery",
    "typee",
    "note",
    "field",
    "subfield",
    "row",
    "plant"
  ]);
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
  checkNull(dataMap, ["municipality", "users"]);
}

void convertSubfield(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["management", "start_date", "end_date"]);
}

void convertExperiment(Map<String, dynamic> dataMap) {
  checkNull(dataMap, "year_type");
  convertToIntList(dataMap, "typee");
  convertToIntList(dataMap, "user");
  convertToIntList(dataMap, "thesis");
  convertToIntList(dataMap, "farm");
}

void convertThesisPlant(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["block", "start_date", "end_date"]);
  convertToIntList(dataMap, "plant");
  convertToIntList(dataMap, "experiment");
  convertToIntList(dataMap, "thesis");
}

void convertObservation(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["time", "note"]);

  convertToIntList(dataMap, "observer");
  convertToIntList(dataMap, "adversity");
  convertToIntList(dataMap, "status");
  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
}

void convertMeasure(Map<String, dynamic> dataMap) {
  checkNull(dataMap, ["time", "note", "value", "integrity"]);

  convertToIntList(dataMap, "observer");
  convertToIntList(dataMap, "valuetype");
  convertToIntList(dataMap, "field");
  convertToIntList(dataMap, "subfield");
  convertToIntList(dataMap, "row");
  convertToIntList(dataMap, "plant");
}
