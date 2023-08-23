import 'dart:convert';
import 'dart:ffi';
import 'package:geojson_vi/geojson_vi.dart';
import 'package:smashlibs/smashlibs.dart';

/// Interface for the models used in the API.
abstract class SerializableObj<T> {
  /// Populates the current object using an input map (from json).
  T populateFromMap(map);

  /// Convert the current object to a dictionary.
  Map<String, dynamic> toMap();

  /// Convert the object to its json representation.
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }

  String getLabel();
}

/// General class for models with only id and name
///
abstract class GeneralSerializable<T>
    extends SerializableObj<GeneralSerializable> {
  late int id;
  late String name;

  @override
  GeneralSerializable<T> populateFromMap(map) {
    id = map["id"];
    name = map["id"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
    };
  }
}

/// General class for models with only id and name
///
abstract class GeneralDescrSerializable<T>
    extends SerializableObj<GeneralDescrSerializable> {
  late int id;
  late String name;
  late String description;

  @override
  GeneralDescrSerializable<T> populateFromMap(map) {
    id = map["id"];
    name = map["name"];
    description = map["description"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
    };
  }
}

/// Farm object used in the main view.
class Farm extends SerializableObj<Farm> {
  late int id;
  int? manager;
  List<int> users = [];
  late String name;
  late String? address;
  late String? website;
  late String? short_code;
  late String? municipality;
  late String? ref;
  String? email;
  late String imageB64;

  String getLabel() {
    return name;
  }

  @override
  Farm populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "";
      address = map["address"];
      website = map["website"];
      imageB64 = map["image"];
      email = map["email"];
      short_code = map["short_code"];
      municipality = map["municipality"];
      ref = map["ref"];
    } else {
      throw ArgumentError("A Farm needs a unique id.");
    }
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "address": address,
      "website": website,
      "image": imageB64,
      "email": email,
      "short_code": short_code,
      "municipality": municipality,
      "ref": ref
    };
  }
}

// Field object used in the fields list view.
class Field extends SerializableObj<Field> {
  int? id;
  String name = "";
  List<dynamic> material = [];
  String currentCulti = "";
  int? parentFarm;
  int? soil;
  String? soilName;
  double? area;
  String imageB64 = "";
  GeoJSONMultiPolygon? geom;
  GeoJSONPoint? centroid;
  List<dynamic> irrigation = [];
  int? management;
  String? managementName;
  Map statsMap = {};

  String getLabel() {
    return name;
  }

  @override
  Field populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "";
      material = map["material"] ?? [];
      currentCulti = map["current_culti"] ?? "";
      soil = map["soil"] ?? null;
      soilName = map["soil_name"] ?? null;
      management = map["management"] ?? null;
      managementName = map["management_name"] ?? null;
      area = map["area"] ?? null;
      parentFarm = map["farm"] ?? null;
      imageB64 = map["image"] ?? "";
      irrigation = map["irrigation"] ?? [];
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONMultiPolygon.fromMap(geomMap);
      }
      var centroidMap = map["centroid"];
      if (centroidMap != null) {
        centroid = GeoJSONPoint.fromMap(centroidMap);
      }

      for (var key in map.keys) {
        var value = map[key];
        if (key.endsWith("_count")) {
          if (value != null) {
            key = key.replaceFirst("_count", "");
            statsMap[key] = value;
          }
        }
        if (key == "row_length") {
          statsMap["row_length"] = value;
        }
      }
    } else {
      throw ArgumentError("A Field needs a unique id.");
    }
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "material": material,
      "current_culti": currentCulti,
      "soil": soil,
      "soil_name": soilName,
      "management": management,
      "management_name": managementName,
      "area": area,
      "farm": parentFarm,
      "image": imageB64,
      "geom": geom?.toJSON(),
      "centroid": centroid?.toJSON(),
      "stats": statsMap,
      "irrigation": irrigation,
    };
  }
}

// Field object used in the fields list view.
class SubField extends SerializableObj<SubField> {
  int? id;
  String name = "";
  List<dynamic> material = [];
  String? currentCulti;
  int? parentField;
  double? area;
  int? management;
  String? managementName;
  GeoJSONPolygon? geom;
  GeoJSONPoint? centroid;
  List<dynamic> irrigation = [];
  Map statsMap = {};

  String getLabel() {
    return name;
  }

  @override
  SubField populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      material = map["material"] ?? [];
      currentCulti = map["current_culti"] ?? "No cultivation";
      parentField = map["field"];
      area = map["area"];
      irrigation = map["irrigation"] ?? [];
      management = map["management"] ?? null;
      managementName = map["management_name"] ?? null;
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONPolygon.fromMap(geomMap);
      }
      var centroidMap = map["centroid"];
      if (centroidMap != null) {
        centroid = GeoJSONPoint.fromMap(centroidMap);
      }

      for (var key in map.keys) {
        var value = map[key];
        if (key.endsWith("_count")) {
          if (value != null) {
            key = key.replaceFirst("_count", "");
            statsMap[key] = value;
          }
        }
        if (key == "row_length") {
          statsMap["row_length"] = value;
        }
      }
    } else {
      throw ArgumentError("A Subfield needs a unique id.");
    }
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "material": material,
      "current_culti": currentCulti,
      "field": parentField,
      "area": area,
      "geom": geom?.toJSON(),
      "centroid": centroid?.toJSON(),
      "stats": statsMap,
      "irrigation": irrigation,
      "management": management,
      "management_name": managementName,
    };
  }
}

// Row object used in the fields list view.
class FieldRow extends SerializableObj<FieldRow> {
  int? id;
  String name = "";
  List<dynamic>? material;
  String? currentCulti;
  int? parentField;
  int? parentSubField;
  double? length;
  GeoJSONLineString? geom;
  List<dynamic>? irrigation;
  Map statsMap = {};

  String getLabel() {
    return name;
  }

  @override
  FieldRow populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      material = map["material"] ?? [];
      currentCulti = map["current_culti"] ?? "No cultivation";
      parentField = map["field"];
      parentSubField = map["subfield"];
      length = map["length"] ?? null;
      irrigation = map["irrigation"] ?? [];
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONLineString.fromMap(geomMap);
      }
      for (var key in map.keys) {
        if (key.endsWith("_count")) {
          var value = map[key];
          if (value != null) {
            key = key.replaceFirst("_count", "");
            statsMap[key] = value;
          }
        }
      }
    } else {
      throw ArgumentError("A Row needs a unique id.");
    }
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "field": parentField,
      "subfield": parentSubField,
      "length": length,
      "material": material,
      "current_culti": currentCulti,
      "geom": geom?.toJSON(),
      "stats": statsMap,
      "irrigation": irrigation,
    };
  }
}

// Plant object used in the fields list view.
class FieldPlant extends SerializableObj<FieldPlant> {
  int? id;
  String? name;
  List<dynamic>? material;
  String? currentCulti;
  int? parentFieldName;
  int? parentSubFieldName;
  int? parentRowName;
  int? block;
  int? position;
  String? tag;
  GeoJSONPoint? geom;
  Map statsMap = {};

  String getLabel() {
    return name ?? "no name";
  }

  @override
  FieldPlant populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      material = map["material"] ?? [];
      currentCulti = map["current_culti"] ?? "No cultivation";
      parentFieldName = map["field"];
      parentSubFieldName = map["subfield"];
      parentRowName = map["row"] ?? null;
      block = map["block"];
      position = map["position"];
      tag = map["tag"] ?? "No tag code";
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONPoint.fromMap(geomMap);
      }
      for (var key in map.keys) {
        if (key.endsWith("_count")) {
          var value = map[key];
          if (value != null) {
            key = key.replaceFirst("_count", "");
            statsMap[key] = value;
          }
        }
      }
    } else {
      throw ArgumentError("A Plant needs a unique id.");
    }
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "field": parentFieldName,
      "subfield": parentSubFieldName,
      "row": parentRowName,
      "material": material,
      "current_culti": currentCulti,
      "block": block,
      "position": position,
      "tag": tag,
      "geom": geom?.toJSON(),
      "stats": statsMap,
    };
  }
}

/// Object containing data for one chart, used in the field detail view.
class ChartData extends SerializableObj<ChartData> {
  late String title;
  var data = [];
  String color = "#FF0000";
  String unit = "";

  String getLabel() {
    return title;
  }

  @override
  ChartData populateFromMap(dataMap) {
    title = dataMap["title"];
    data = dataMap["values"];
    color = dataMap["color"] ?? color;
    unit = dataMap["unit"] ?? unit;

    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "datatype": title,
      "color": color,
      "unit": unit,
      "data": data,
    };
  }
}

class MaterialData extends SerializableObj<MaterialData> {
  int? id;
  String start = "";
  String? end;
  List<dynamic>? field;
  List<dynamic>? subfield;
  List<dynamic>? row;
  int? variety;
  String? variety_name;
  String? specie;
  String? genus;
  String? family;
  bool? active;
  int? spacing;
  String? system;
  String? form;
  String? status;
  String? clone;
  String? rootstock;

  String getLabel() {
    return "${variety_name} ${start}"; // TODO check
  }

  @override
  MaterialData populateFromMap(map) {
    id = map["id"];
    start = map["start"];
    end = map["end"];
    field = map["field"] ?? [];
    subfield = map["subfield"] ?? [];
    row = map["row"] ?? [];
    variety = map["variety"];
    variety_name = map["variety_name"];
    specie = map["specie"];
    genus = map["genus"];
    family = map["family"];
    spacing = map["spacing"];
    system = map["system"];
    form = map["form"];
    status = map["status"];
    clone = map["clone"];
    rootstock = map["rootstock"];
    active = map["active"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "start": start,
      "end": end,
      "field": field,
      "subfield": subfield,
      "row": row,
      "variety": variety,
      "variety_name": variety_name,
      "specie": specie,
      "genus": genus,
      "family": family,
      "spacing": spacing,
      "system": system,
      "form": form,
      "status": status,
      "clone": clone,
      "rootstock": rootstock,
      "active": active,
    };
  }
}

class OpeningData extends SerializableObj<OpeningData> {
  int? id;
  String startDate = "";
  String? endDate;
  String? startTime;
  String? endTime;
  String repeat = "";

  String getLabel() {
    return "$id";
  }

  @override
  OpeningData populateFromMap(map) {
    id = map["id"];
    startDate = map["start_date"];
    endDate = map["end_date"];
    startTime = map["start_time"];
    endTime = map["end_time"];
    repeat = map["repeat"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "start_date": startDate,
      "end_date": endDate,
      "start_time": startTime,
      "end_time": endTime,
      "repeat": repeat,
    };
  }

  @override
  String toString() {
    String out = '';
    if (startDate != '') {
      out += "start date: $startDate, ";
    }
    if (endDate != '') {
      out += "end date: $endDate, ";
    }
    out += "start time: $startTime, end time: $endTime";
    if (repeat != '') {
      out += ' $repeat';
    }
    return out;
  }
}

class IrrigationData extends SerializableObj<IrrigationData> {
  int? id;
  int? irriType;
  String? irriType_name;
  bool? active;
  List<dynamic>? field;
  List<dynamic>? subfield;
  List<dynamic>? row;
  List<dynamic>? openings;
  double? value;
  int? unit;
  String? unit_name;

  String getLabel() {
    return "$irriType_name";
  }

  @override
  IrrigationData populateFromMap(map) {
    id = map["id"];
    irriType = map["irri_type"];
    irriType_name = map["irri_type_name"];
    field = map["field"] ?? [];
    subfield = map["subfield"] ?? [];
    row = map["row"] ?? [];
    openings = map["openings"] ?? [];
    value = map["value"];
    unit = map["unit"];
    unit_name = map["unit_name"];
    active = map["active"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "irri_type": irriType,
      "irri_type_name": irriType_name,
      "field": field,
      "subfield": subfield,
      "row": row,
      "active": active,
      "openings": openings,
      "value": value,
      "unit": unit,
      "unit_name": unit_name
    };
  }
}

class RemoteBandData extends SerializableObj<RemoteBandData> {
  late int id;
  late String name;
  String? description = "";

  String getLabel() {
    return name;
  }

  @override
  RemoteBandData populateFromMap(map) {
    id = map["id"];
    name = map["name"];
    description = map["description"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
    };
  }

  @override
  bool operator ==(other) => other is RemoteBandData && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class RemoteSensor extends SerializableObj<RemoteSensor> {
  late int id;
  late String name;
  late String description;
  late String uid;
  late String url;
  late int farmId;

  String getLabel() {
    return name;
  }

  @override
  RemoteSensor populateFromMap(map) {
    id = map["id"];
    name = map["name"] ?? "no name";
    description = map["description"] ?? "no description";
    uid = map["uid"] ?? "no uid";
    url = map["url"] ?? "no url";
    farmId = map["farm"] ?? -1;
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "uid": uid,
      "url": url,
      "farm": farmId
    };
  }

  @override
  bool operator ==(other) => other is RemoteSensor && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class FieldImage {
  late int id;
  /*TODO in future this should became an integer*/
  late String sensor;
  late String timestamp;
}

class Machinery extends SerializableObj<Machinery> {
  int? id;
  String? model;
  int? farm;
  String? farm_name;
  //late String farm_name;
  int? brand;
  String? brand_name;
  //late String brand_name;
  int? type;
  String? type_name;
  //late String type_name;
  String? uid;
  int? year;
  int? capacity;

  String getLabel() {
    String this_brand = brand_name ?? "";
    String this_model = model ?? "";
    if (this_brand != "" && this_model != "") {
      return "${this_brand}, ${this_model}";
    } else if (this_brand == "" && this_model != "") {
      return this_brand;
    } else if (this_brand != "" && this_model == "") {
      return this_model;
    }
    return id.toString();
  }

  @override
  Machinery populateFromMap(map) {
    id = map["id"];
    model = map["model"] ?? "no model";
    farm = map["farm"];
    farm_name = map["farm_name"];
    brand = map["brand"];
    brand_name = map["brand_name"];
    type = map["typee"];
    type_name = map["type_name"];
    uid = map["uid"] ?? "";
    year = map["year"] ?? null;
    capacity = map["capacity"] ?? null;
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "model": model,
      "farm": farm,
      "farm_name": farm_name,
      "brand": brand,
      "brand_name": brand_name,
      "typee": type,
      "type_name": type_name,
      "uid": uid,
      "year": year,
      "capacity": capacity
    };
  }

  @override
  bool operator ==(other) => other is Machinery && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Operation extends SerializableObj<Operation> {
  int? id;
  String? date;
  int? user;
  int? typee;
  String? typee_name;
  String? note;
  int? machinery;
  String? machinery_name;
  List<dynamic>? field;
  List<dynamic>? subfield;
  List<dynamic>? row;
  List<dynamic>? plant;

  String getLabel() {
    String output = "";
    if (typee_name != null) {
      output = "${typee_name}";
    }
    if (date != null) {
      output = output + " ${date}";
    }
    if (output == "") {
      output = id.toString();
    }
    return output;
  }

  @override
  Operation populateFromMap(map) {
    id = map["id"];
    date = map["date"];
    user = map["user"];
    machinery = map["machinery"];
    machinery_name = map["machinery_name"];
    typee = map["typee"];
    typee_name = map["typee_name"];
    note = map["note"] ?? "";
    field = map["field"] ?? [];
    subfield = map["subfield"] ?? [];
    row = map["row"] ?? [];
    plant = map["plant"] ?? [];

    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "date": date,
      "user": user,
      "machinery": machinery,
      "machinery_name": machinery_name,
      "typee": typee,
      "typee_name": typee_name,
      "note": note,
      "field": field,
      "subfield": subfield,
      "row": row,
      "plant": plant
    };
  }

  @override
  bool operator ==(other) => other is Operation && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Treatment extends SerializableObj<Treatment> {
  int? id;
  String? date;
  int? user;
  int? typee;
  double? mixture;
  String? typee_name;
  String? note;
  int? machinery;
  String? machinery_name;
  int? adversity;
  String? adversity_name;
  List<dynamic>? products;
  List<dynamic>? field;
  List<dynamic>? subfield;
  List<dynamic>? row;
  List<dynamic>? plant;

  String getLabel() {
    String output = "";
    if (typee_name != null) {
      output = "${typee_name}";
    }
    if (adversity_name != null) {
      output = output + " ${adversity_name}";
    }
    if (date != null) {
      output = output + ", ${date}";
    }
    return output;
  }

  @override
  Treatment populateFromMap(map) {
    id = map["id"];
    date = map["date"];
    user = map["user"];
    typee = map["typee"];
    mixture = map["mixture"];
    adversity = map["adversity"];
    adversity_name = map["adversity_name"];
    machinery = map["machinery"];
    machinery_name = map["machinery_name"];
    typee = map["typee"];
    typee_name = map["typee_name"];
    products = map["products"] ?? [];
    note = map["note"] ?? "";
    field = map["field"] ?? [];
    subfield = map["subfield"] ?? [];
    row = map["row"] ?? [];
    plant = map["plant"] ?? [];

    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "date": date,
      "user": user,
      "mixture": mixture,
      "adversity": adversity,
      "adversity_name": adversity_name,
      "machinery": machinery,
      "machinery_name": machinery_name,
      "typee": typee,
      "typee_name": typee_name,
      "products": products,
      "note": note,
      "field": field,
      "subfield": subfield,
      "row": row,
      "plant": plant
    };
  }

  @override
  bool operator ==(other) => other is Treatment && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
