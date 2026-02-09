import 'dart:convert';
import 'package:geojson_vi/geojson_vi.dart';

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
  int? id;
  String? naturalName;
  String? imageB64;
  String name = "";
  String? turmi_id;
  String? address;
  String? zone;
  String? woreda;
  String? kebele;
  String? website;
  String? email;
  String? phone;
  GeoJSONPoint? geom;
  GeoJSONMultiPolygon? boundary;
  String? short_code;
  String? ref;
  String? region;
  String? postal_code;
  List<dynamic>? manager;
  String? municipality;
  List<int> users = [];
  List<dynamic> type = [];

  String getLabel() {
    return name;
  }

  @override
  Farm populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      naturalName = map["natural_name"] ?? "";
      imageB64 = map["image"] ?? "";
      name = map["name"] ?? "";
      turmi_id = map["turmi_id"] ?? "";
      address = map["address"] ?? "";
      zone = map["zone"] ?? "";
      woreda = map["woreda"] ?? "";
      kebele = map["kebele"] ?? "";
      website = map["website"] ?? "";
      email = map["email"] ?? "";
      phone = map["phone"] ?? "";
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONPoint.fromMap(geomMap);
      }
      var boundaryMap = map["boundary"];
      if (boundaryMap != null) {
        boundary = GeoJSONMultiPolygon.fromMap(boundaryMap);
      }
      short_code = map["short_code"] ?? "";
      ref = map["ref"] ?? "";
      region = map["region"] ?? "";
      postal_code = map["postal_code"] ?? "";
      manager = map["manager"] ?? [];
      municipality = map["municipality"] ?? "";
      users = map["users"]?.cast<int>() ?? [];
      type = map["type"] ?? [];
    } else {
      throw ArgumentError("A Farm needs a unique id.");
    }
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "natural_name": naturalName,
      "image": imageB64,
      "name": name,
      "turmi_id": turmi_id,
      "address": address,
      "zone": zone,
      "woreda": woreda,
      "kebele": kebele,
      "website": website,
      "email": email,
      "phone": phone,
      "geom": geom?.toJSON(),
      "boundary": boundary?.toJSON(),
      "short_code": short_code,
      "ref": ref,
      "region": region,
      "postal_code": postal_code,
      "manager": manager,
      "municipality": municipality,
      "users": users,
      "type": type
    };
  }
}

// Field object used in the fields list view.
class Field extends SerializableObj<Field> {
  int? id;
  String name = "";
  int? parentFarm;
  int? type;
  int? soil;
  String? soilName;
  double? area;
  String imageB64 = "";
  GeoJSONMultiPolygon? geom;
  GeoJSONPoint? centroid;
  int? management;
  String? managementName;
  String? note;
  Map lastsMap = {};
  Map statsMap = {};
  Map activesMap = {};
  List<int>? activeMaterialsId;

  String getLabel() {
    return name;
  }

  @override
  Field populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "";
      type = map["type"] ?? null;
      soil = map["soil"] ?? null;
      soilName = map["soil_name"] ?? null;
      management = map["management"] ?? null;
      managementName = map["management_name"] ?? null;
      area = map["area"] ?? null;
      parentFarm = map["farm"] ?? null;
      imageB64 = map["image"] ?? "";
      note = map["note"] ?? null;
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
            key = key.replaceFirst("_count", "_number");
            statsMap[key] = value;
          }
        }
        if (key == "row_length") {
          statsMap["row_length"] = value;
        }
        if (key.startsWith("last_")) {
          if (value != null) {
            lastsMap[key] = value;
          }
        } else if (key.startsWith("active_") && !key.endsWith("_id")) {
          if (value != null) {
            activesMap[key] = value;
          }
        } else if (key.startsWith("active_") && key.endsWith("_id")) {
          if (value != null) {
            activeMaterialsId = value.cast<int>();
          }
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
      "soil": soil,
      "note": note,
      "soil_name": soilName,
      "management": management,
      "management_name": managementName,
      "type": type,
      "area": area,
      "farm": parentFarm,
      "image": imageB64,
      "geom": geom?.toJSON(),
      "centroid": centroid?.toJSON(),
      "stats": statsMap,
      "lasts": lastsMap,
      "actives": activesMap,
      "active_materials_id": activeMaterialsId
    };
  }
}

// Field object used in the fields list view.
class SubField extends SerializableObj<SubField> {
  int? id;
  String name = "";
  int? parentField;
  double? area;
  int? management;
  String? managementName;
  int? type;
  GeoJSONPolygon? geom;
  GeoJSONPoint? centroid;
  String? note;
  Map statsMap = {};
  Map lastsMap = {};
  Map activesMap = {};
  List<int>? activeMaterialsId;

  String getLabel() {
    return name;
  }

  @override
  SubField populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "";
      parentField = map["field"];
      area = map["area"];
      management = map["management"] ?? null;
      managementName = map["management_name"] ?? null;
      type = map["type"] ?? null;
      note = map["note"] ?? null;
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
            key = key.replaceFirst("_count", "_number");
            statsMap[key] = value;
          }
        }
        if (key == "row_length") {
          statsMap["row_length"] = value;
        }
        if (key.startsWith("last_")) {
          if (value != null) {
            lastsMap[key] = value;
          }
        } else if (key.startsWith("active_") && !key.endsWith("_id")) {
          if (value != null) {
            activesMap[key] = value;
          }
        } else if (key.startsWith("active_") && key.endsWith("_id")) {
          if (value != null) {
            activeMaterialsId = value.cast<int>();
          }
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
      "field": parentField,
      "area": area,
      "type": type,
      "note": note,
      "geom": geom?.toJSON(),
      "centroid": centroid?.toJSON(),
      "stats": statsMap,
      "lasts": lastsMap,
      "management": management,
      "management_name": managementName,
      "actives": activesMap,
      "active_materials_id": activeMaterialsId
    };
  }
}

// Row object used in the fields list view.
class FieldRow extends SerializableObj<FieldRow> {
  int? id;
  String name = "";
  int? parentField;
  int? parentSubField;
  double? length;
  GeoJSONLineString? geom;
  String? note;
  Map statsMap = {};
  Map lastsMap = {};
  Map activesMap = {};
  List<int>? activeMaterialsId;

  String getLabel() {
    return name;
  }

  @override
  FieldRow populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "";
      parentField = map["field"];
      parentSubField = map["subfield"];
      length = map["length"] ?? null;
      note = map["note"] ?? null;
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONLineString.fromMap(geomMap);
      }
      for (var key in map.keys) {
        var value = map[key];
        if (key.endsWith("_count")) {
          if (value != null) {
            key = key.replaceFirst("_count", "_number");
            statsMap[key] = value;
          }
        }
        if (key.startsWith("last_")) {
          if (value != null) {
            lastsMap[key] = value;
          }
        } else if (key.startsWith("active_") && !key.endsWith("_id")) {
          if (value != null) {
            activesMap[key] = value;
          }
        } else if (key.startsWith("active_") && key.endsWith("_id")) {
          if (value != null) {
            activeMaterialsId = value.cast<int>();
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
      "note": note,
      "geom": geom?.toJSON(),
      "stats": statsMap,
      "lasts": lastsMap,
      "actives": activesMap,
      "active_materials_id": activeMaterialsId
    };
  }
}

// Plant object used in the fields list view.
class FieldPlant extends SerializableObj<FieldPlant> {
  int? id;
  String? name;
  String? labelname;
  int? parentFieldName;
  int? parentSubFieldName;
  int? parentRowName;
  int? block;
  int? position;
  String? tag;
  GeoJSONPoint? geom;
  String? note;
  Map statsMap = {};
  Map lastsMap = {};
  Map activesMap = {};
  List<int>? activeMaterialsId;
  String? icon;
  String? thesisName;
  String? experimentName;
  bool? uneven_aged;

  String getLabel() {
    if (name != null && name != "") {
      return name ?? "";
    } else if (labelname != null && labelname != "") {
      return labelname ?? "";
    }
    return "";
  }

  @override
  FieldPlant populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "";
      labelname = map["full_name"] ?? "";
      parentFieldName = map["field"];
      parentSubFieldName = map["subfield"] ?? null;
      parentRowName = map["row"] ?? null;
      block = map["block"] ?? null;
      position = map["position"] ?? null;
      tag = map["tag"] ?? null;
      note = map["note"] ?? null;
      icon = map["icon"] ?? null;
      thesisName = map["thesis_name"] ?? null;
      experimentName = map["experiment_name"] ?? null;
      uneven_aged = map["uneven_aged"] ?? false;
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONPoint.fromMap(geomMap);
      }
      for (var key in map.keys) {
        var value = map[key];
        if (key.endsWith("_count")) {
          if (value != null) {
            key = key.replaceFirst("_count", "_number");
            statsMap[key] = value;
          }
        }
        if (key.startsWith("last_")) {
          if (value != null) {
            lastsMap[key] = value;
          }
        } else if (key.startsWith("active_") && !key.endsWith("_id")) {
          if (value != null) {
            activesMap[key] = value;
          }
        } else if (key.startsWith("active_") && key.endsWith("_id")) {
          if (value != null) {
            activeMaterialsId = value.cast<int>();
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
      "full_name": labelname,
      "field": parentFieldName,
      "subfield": parentSubFieldName,
      "row": parentRowName,
      "block": block,
      "position": position,
      "tag": tag,
      "note": note,
      "geom": geom?.toJSON(),
      "stats": statsMap,
      "lasts": lastsMap,
      "actives": activesMap,
      "active_materials_id": activeMaterialsId,
      "thesis_name": thesisName,
      "experiment_name": experimentName,
      "icon": icon,
      "uneven_aged": uneven_aged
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
  String start_date = "";
  String? end_date;
  List<dynamic>? field;
  List<dynamic>? subfield;
  List<dynamic>? row;
  List<dynamic>? plant;
  int? variety;
  String? variety_name;
  int? specie;
  int? genus;
  int? family;
  bool? active;
  int? spacing;
  int? system;
  int? form;
  int? status;
  int? clone;
  int? rootstock;
  int? rootstock_clone;
  int? creation_type;
  int? nursery;
  int? supplier;
  String? full_name;

  String getLabel() {
    return "${full_name}";
  }

  @override
  MaterialData populateFromMap(map) {
    id = map["id"];
    start_date = map["start_date"] ?? "";
    end_date = map["end_date"];
    field = map["field"] ?? [];
    subfield = map["subfield"] ?? [];
    row = map["row"] ?? [];
    plant = map["plant"] ?? [];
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
    rootstock_clone = map["rootstock_clone"];
    active = map["active"];
    creation_type = map["creation_type"];
    nursery = map["nursery"];
    supplier = map["supplier"];
    full_name = map["natural_name"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "start_date": start_date,
      "end_date": end_date,
      "field": field,
      "subfield": subfield,
      "row": row,
      "plant": plant,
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
      "rootstock_clone": rootstock_clone,
      "active": active,
      "nursery": nursery,
      "creation_type": creation_type,
      "supplier": supplier,
      "natural_name": full_name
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
  int? id;
  String? name;
  String? description;
  String? uid;
  String? url;
  int? farmId;

  String getLabel() {
    return name!;
  }

  @override
  RemoteSensor populateFromMap(map) {
    id = map["id"];
    name = map["name"] ?? "";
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

class OperationType extends SerializableObj<OperationType> {
  int? id;
  String? name;
  String? description;
  // String? shortname" -> "BBCH"
  // String? natural_name" -> "BBCH"
  // double? min" -> "0.0000"
  // double? max" -> "99.0000"
  // String? color" -> null
  // String? unit_name" -> "Non-Standard Units"
  // int unit" -> 5

  String getLabel() {
    return name ?? "";
  }

  @override
  OperationType populateFromMap(map) {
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
  bool operator ==(other) => other is OperationType && other.id == id;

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

class Experiment extends SerializableObj<Experiment> {
  int? id;
  String? name;
  String? description;
  String? start_date;
  String? end_date;
  List<dynamic>? farmId;
  List<dynamic>? user;
  String? year_type;
  List<dynamic>? typee;
  List<String>? typee_name;
  List<dynamic>? thesis;
  List<String>? thesis_name;
  Map statsMap = {};
  List<dynamic>? field;

  String getLabel() {
    String output = "${name} ${start_date}";
    if (end_date != null) {
      output = output + "- ${end_date}";
    }
    return output;
  }

  @override
  Experiment populateFromMap(map) {
    id = map["id"];
    name = map["name"];
    start_date = map["start_date"];
    end_date = map["end_date"];
    user = map["user"] ?? [];
    year_type = map["year_type"];
    thesis = map["thesis"] ?? [];
    typee = map["typee"] ?? [];
    farmId = map["farm"];
    field = map["field"] ?? [];

    for (var key in map["stats"].keys) {
      statsMap[key] = map["stats"][key];
    }
    for (var key in map["typee_name"]) {
      typee_name?.add(key);
    }
    for (var key in map["thesis_name"]) {
      thesis_name?.add(key);
    }
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "start_date": start_date,
      "end_date": end_date,
      "user": user,
      "typee": typee,
      "typee_name": typee_name,
      "year_type": year_type,
      "thesis": thesis,
      "thesis_name": thesis_name,
      "farm": farmId,
      "stats": statsMap,
      "field": field,
      "stats": statsMap
    };
  }

  @override
  bool operator ==(other) => other is Experiment && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class MeasureType extends SerializableObj<MeasureType> {
  int? id;
  String? name;
  String? description;
  // String? shortname" -> "BBCH"
  // String? natural_name" -> "BBCH"
  // double? min" -> "0.0000"
  // double? max" -> "99.0000"
  // String? color" -> null
  // String? unit_name" -> "Non-Standard Units"
  // int unit" -> 5

  String getLabel() {
    return name ?? "no label";
  }

  @override
  MeasureType populateFromMap(map) {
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
  bool operator ==(other) => other is Experiment && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Adversity extends SerializableObj<Adversity> {
  int? id;
  String? name;

  String getLabel() {
    return name ?? "no label";
  }

  @override
  Adversity populateFromMap(map) {
    id = map["id"];
    name = map["name"];
    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
    };
  }

  @override
  bool operator ==(other) => other is Experiment && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Thesis extends SerializableObj<Thesis> {
  int? id;
  String? name;
  String? description;
  String? code;
  List<dynamic>? farmId;
  List<dynamic>? farm_name;

  String getLabel() {
    return name ?? "";
  }

  @override
  Thesis populateFromMap(map) {
    id = map["id"];
    name = map["name"];
    description = map["description"];
    code = map["code"];
    farmId = map["farm"];
    farm_name = map["farm_name"];

    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "code": code,
      "farm": farmId,
      "farm_name": farm_name
    };
  }

  @override
  bool operator ==(other) => other is Thesis && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class ThesisPlant extends SerializableObj<ThesisPlant> {
  int? id;
  String? label;
  String? start_date;
  String? end_date;
  int? plant;
  String? plant_name;
  int? thesis;
  String? thesis_name;
  int? experiment;
  String? experiment_name;
  int? block;
  String? block_name;

  String getLabel() {
    return thesis_name! + " " + plant_name!;
  }

  @override
  ThesisPlant populateFromMap(map) {
    id = map["id"];
    label = map["label"];
    start_date = map["start_date"];
    end_date = map["end_date"];
    plant = map["plant"];
    plant_name = map["plant_name"];
    thesis = map["thesis"];
    thesis_name = map["thesis_name"];
    experiment = map["experiment"];
    experiment_name = map["experiment_name"];
    block = map["block"];
    block_name = map["block_name"];

    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "label": label,
      "start_date": start_date,
      "end_date": end_date,
      "plant": plant,
      "plant_name": plant_name,
      "thesis": thesis,
      "thesis_name": thesis_name,
      "experiment": experiment,
      "experiment_name": experiment_name,
      "block": block,
      "block_name": block_name
    };
  }

  @override
  bool operator ==(other) => other is ThesisPlant && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Observation extends SerializableObj<Observation> {
  int? id;
  String? time;
  int? status;
  String? status_name;
  String? note;
  int? observer;
  String? observer_name;
  int? adversity;
  String? adversity_name;
  List<dynamic>? field;
  List<dynamic>? subfield;
  List<dynamic>? row;
  List<dynamic>? plant;

  String getLabel() {
    String output = "";
    if (adversity_name != null) {
      output = output + " ${adversity_name}";
    }
    if (time != null) {
      output = output + ", ${time}";
    }
    return output;
  }

  @override
  Observation populateFromMap(map) {
    id = map["id"];
    time = map["time"];
    status = map["status"];
    status_name = map["status_name"];
    observer = map["observer"];
    observer_name = map["observer_name"];
    adversity = map["adversity"];
    adversity_name = map["adversity_name"];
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
      "time": time,
      "status": status,
      "status_name": status_name,
      "adversity": adversity,
      "adversity_name": adversity_name,
      "observer": observer,
      "observer_name": observer_name,
      "note": note,
      "field": field,
      "subfield": subfield,
      "row": row,
      "plant": plant
    };
  }

  @override
  bool operator ==(other) => other is Observation && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Measure extends SerializableObj<Measure> {
  int? id;
  String? time;
  double? value;
  int? observer;
  String? observer_name;
  int? valuetype;
  String? valuetype_name;
  bool? integrity;
  String? note;
  List<dynamic>? field;
  List<dynamic>? subfield;
  List<dynamic>? row;
  List<dynamic>? plant;

  String getLabel() {
    String output = value.toString();
    if (valuetype_name != null) {
      output = output + " ${valuetype_name}";
    }
    if (time != null) {
      output = output + ", ${time}";
    }
    return output;
  }

  @override
  Measure populateFromMap(map) {
    id = map["id"];
    time = map["time"];
    valuetype = map["valuetype"];
    valuetype_name = map["valuetype_name"];
    observer = map["observer"];
    observer_name = map["observer_name"];
    integrity = map["integrity"];
    value = map["value"];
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
      "time": time,
      "valuetype": valuetype,
      "valuetype_name": valuetype_name,
      "integrity": integrity,
      "value": value,
      "observer": observer,
      "observer_name": observer_name,
      "note": note,
      "field": field,
      "subfield": subfield,
      "row": row,
      "plant": plant
    };
  }

  @override
  bool operator ==(other) => other is Measure && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class FieldPole extends SerializableObj<FieldPole> {
  int? id;
  String? type;
  String? type_name;
  int? parentRowName;
  int? parentSubFieldName;
  int? parentFieldName;
  int? parentFarmName;
  GeoJSONPoint? geom;
  String? note;

  @override
  FieldPole populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      parentFarmName = map["farm"];
      parentFieldName = map["field"] ?? null;
      parentSubFieldName = map["subfield"] ?? null;
      parentRowName = map["row"] ?? null;
      type = map["typee"] ?? null;
      type_name = map["typee_name"] ?? null;
      note = map["note"] ?? null;
      var geomMap = map["geom"];
      if (geomMap != null) {
        geom = GeoJSONPoint.fromMap(geomMap);
      }
    } else {
      throw ArgumentError("A Pole needs a unique id.");
    }
    return this;
  }

  String getLabel() {
    String output = "Pole";
    if (type_name != null) {
      output = output + " ${type_name}";
    }
    return output;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "typee": type,
      "field": parentFieldName,
      "subfield": parentSubFieldName,
      "row": parentRowName,
      "farm": parentFarmName,
      "note": note,
      "geom": geom?.toJSON(),
    };
  }

  @override
  bool operator ==(other) => other is FieldPole && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class User extends SerializableObj<User> {
  int? id;
  String? username;
  String? first_name;
  String? last_name;

  @override
  User populateFromMap(map) {
    id = map["id"];
    username = map["username"];
    first_name = map["first_name"] ?? null;
    last_name = map["last_name"] ?? null;

    return this;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "username": username,
      "first_name": first_name,
      "last_name": last_name
    };
  }

  String getLabel() {
    String output = "";
    if (first_name != null) {
      output += first_name!;
      if (last_name != null) {
        output += " " + last_name!;
      }
    } else {
      output = username!;
    }
    return output;
  }

  @override
  bool operator ==(other) => other is User && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
