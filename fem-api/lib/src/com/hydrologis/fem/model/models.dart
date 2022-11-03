import 'dart:convert';
import 'dart:ffi';
import 'package:geojson_vi/geojson_vi.dart';

/// Interface for the models used in the API.
abstract class SerializableObj<T> {
  /// Populates the current object using an input map (from json).
  T populateFromMap(map);

  /// Convert the current object to a dictionary.
  Map toMap();

  /// Convert the object to its json representation.
  String toJsonString();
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
  Map toMap() {
    return {
      "id": id,
      "name": name,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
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
  Map toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

/// Farm object used in the main view.
class Farm implements SerializableObj<Farm> {
  late int id;
  String? manager;
  List<String> users = [];
  late String name;
  late String address;
  late String website;
  String? email;
  late String imageB64;

  @override
  Farm populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      address = map["address"] ?? "No Address";
      website = map["website"] ?? "No Website";
      imageB64 = map["image"] ?? "";
    } else {
      throw ArgumentError("A Farm needs a unique id.");
    }
    return this;
  }

  @override
  Map toMap() {
    return {
      "id": id,
      "name": name,
      "address": address,
      "website": website,
      "image": imageB64,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

// Field object used in the fields list view.
class Field implements SerializableObj<Field> {
  late int id;
  late String name;
  late List<dynamic> design;
  late String currentCulti;
  late String parentFarmName;
  late String soil;
  late String imageB64;
  late GeoJSONMultiPolygon geom;
  late GeoJSONPoint centroid;
  late List<dynamic> irrigation;
  Map statsMap = {};

  @override
  Field populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      design = map["design"] ?? [];
      currentCulti = map["current_culti"] ?? "No cultivation";
      soil = map["soil"] ?? "No soil info";
      parentFarmName = map["farm"] ?? "No parent farm set.";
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
        if (key.endsWith("_count")) {
          var value = map[key];
          if (value != null) {
            key = key.replaceFirst("_count", "");
            statsMap[key] = value;
          }
        }
      }
    } else {
      throw ArgumentError("A Field needs a unique id.");
    }
    return this;
  }

  @override
  Map toMap() {
    return {
      "name": name,
      "design": design,
      "current_culti": currentCulti,
      "soil": soil,
      "farm": parentFarmName,
      "image": imageB64,
      "geom": geom.toJSON(),
      "centroid": centroid.toJSON(),
      "stats": statsMap,
      "irrigation": irrigation,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

// Field object used in the fields list view.
class SubField implements SerializableObj<SubField> {
  late int id;
  late String name;
  late List<dynamic> design;
  late String currentCulti;
  late String parentFieldName;
  late GeoJSONMultiPolygon geom;
  late GeoJSONPoint centroid;
  late List<dynamic> irrigation;
  Map statsMap = {};

  @override
  SubField populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      design = map["design"] ?? [];
      currentCulti = map["current_culti"] ?? "No cultivation";
      parentFieldName = map["field"] ?? "No parent farm set.";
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
        if (key.endsWith("_count")) {
          var value = map[key];
          if (value != null) {
            key = key.replaceFirst("_count", "");
            statsMap[key] = value;
          }
        }
      }
    } else {
      throw ArgumentError("A Field needs a unique id.");
    }
    return this;
  }

  @override
  Map toMap() {
    return {
      "name": name,
      "design": design,
      "current_culti": currentCulti,
      "farm": parentFieldName,
      "geom": geom.toJSON(),
      "centroid": centroid.toJSON(),
      "stats": statsMap,
      "irrigation": irrigation,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

// Row object used in the fields list view.
class FieldRow implements SerializableObj<FieldRow> {
  late int id;
  late String name;
  late List<dynamic> design;
  late String currentCulti;
  late String parentFieldName;
  late GeoJSONLineString geom;
  late List<dynamic> irrigation;
  Map statsMap = {};

  @override
  FieldRow populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      design = map["design"] ?? [];
      currentCulti = map["current_culti"] ?? "No cultivation";
      parentFieldName = map["field"] ?? "No parent farm set.";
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
  Map toMap() {
    return {
      "name": name,
      "field": parentFieldName,
      "design": design,
      "current_culti": currentCulti,
      "geom": geom.toJSON(),
      "stats": statsMap,
      "irrigation": irrigation,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

// Plant object used in the fields list view.
class FieldPlant implements SerializableObj<FieldPlant> {
  late int id;
  late String name;
  late List<dynamic> design;
  late String currentCulti;
  late String parentFieldName;
  late String parentRowName;
  int? block;
  int? position;
  late String tag;
  late GeoJSONPoint geom;
  Map statsMap = {};

  @override
  FieldPlant populateFromMap(map) {
    var id = map["id"];
    if (id != null) {
      this.id = id;
      name = map["name"] ?? "No Name";
      design = map["design"] ?? [];
      currentCulti = map["current_culti"] ?? "No cultivation";
      parentFieldName = map["field"] ?? "No parent field set";
      parentRowName = map["row"] ?? "No parent row set";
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
  Map toMap() {
    return {
      "name": name,
      "field": parentFieldName,
      "row": parentRowName,
      "design": design,
      "current_culti": currentCulti,
      "block": block,
      "position": position,
      "tag": tag,
      "geom": geom.toJSON(),
      "stats": statsMap,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

/// Object containing data for one chart, used in the field detail view.
class ChartData implements SerializableObj<ChartData> {
  late String title;
  var data = [];
  String color = "#FF0000";
  String unit = "";

  @override
  ChartData populateFromMap(dataMap) {
    title = dataMap["title"];
    data = dataMap["values"];
    color = dataMap["color"] ?? color;
    unit = dataMap["unit"] ?? unit;

    return this;
  }

  @override
  Map toMap() {
    return {
      "datatype": title,
      "color": color,
      "unit": unit,
      "data": data,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

class DesignData implements SerializableObj<DesignData> {
  late int id;
  late String start;
  String? end;
  late String parentFarm;
  late String variety;
  late String specie;
  late String genus;
  late String family;
  late bool active;
  String? spacing;
  String? system;
  String? form;
  String? status;
  String? clone;
  String? rootstock;

  @override
  DesignData populateFromMap(map) {
    id = map["id"];
    start = map["start"];
    end = map["end"];
    parentFarm = map["farm"];
    variety = map["variety"];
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
  Map toMap() {
    return {
      "id": id,
      "start": start,
      "end": end,
      "farm": parentFarm,
      "variety": variety,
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

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

class OpeningData implements SerializableObj<OpeningData> {
  late int id;
  late String startDate;
  late String endDate;
  late String startTime;
  late String endTime;
  late String repeat;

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
  Map toMap() {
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
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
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

class IrrigationData implements SerializableObj<IrrigationData> {
  late int id;
  late String irriType;
  late String field;
  late bool active;
  String? row;
  String? subfield;
  late List<dynamic> openings;
  Float? value;
  String? unit;

  @override
  IrrigationData populateFromMap(map) {
    id = map["id"];
    irriType = map["irri_type"];
    field = map["field"];
    subfield = map["subfield"];
    row = map["row"];
    openings = map["openings"] ?? [];
    value = map["value"];
    unit = map["unit"];
    active = map["active"];
    return this;
  }

  @override
  Map toMap() {
    return {
      "id": id,
      "irri_type": irriType,
      "field": field,
      "subfield": subfield,
      "row": row,
      "active": active,
      "openings": openings,
      "value": value,
      "unit": unit,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }
}

class RemoteBandData extends SerializableObj<RemoteBandData> {
  late int id;
  late String name;
  late String description;

  @override
  RemoteBandData populateFromMap(map) {
    id = map["id"];
    name = map["name"];
    description = map["description"];
    return this;
  }

  @override
  Map toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
    };
  }

  @override
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }

  @override
  bool operator ==(other) => other is RemoteBandData && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class RemoteSensor implements SerializableObj<RemoteSensor> {
  late int id;
  late String name;
  late String description;
  late String uid;
  late String url;
  late String farmId;

  @override
  RemoteSensor populateFromMap(map) {
    id = map["id"];
    name = map["name"] ?? "no name";
    description = map["description"] ?? "no description";
    uid = map["uid"] ?? "no uid";
    url = map["url"] ?? "no url";
    farmId = map["farm"] ?? "no farm id";
    return this;
  }

  @override
  Map toMap() {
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
  String toJsonString() {
    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toMap());
  }

  @override
  bool operator ==(other) => other is RemoteSensor && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class FieldImage {
  late int id;
  late String sensor;
  late String timestamp;
}
