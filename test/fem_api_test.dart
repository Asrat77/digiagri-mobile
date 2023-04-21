import 'dart:convert';

import 'package:test/test.dart';
import 'package:femfields/com/hydrologis/femfields/api/model/models.dart';
import 'package:femfields/com/hydrologis/femfields/api/auth/api_connection.dart';

void main() {
  group('Tests for the FEM API', () {
    String? token = "f3463504ee427a5c7ee3c30216f49c0959dfd5c8";
    Map? config;
    FemApi? femApi;
    setUpAll(() {
      return Future(() async {
        config = {
          FemApi.FEMAPI_KEY_USERNAME: "", //"your user",
          FemApi.FEMAPI_KEY_PASSWORD: "", //"your pwd",
          FemApi.FEMAPI_KEY_BASEURL: "", //"https://yourserverhere/",
        };

        if (token == null) {
          var authenticator = TokenAuthentication();
          authenticator.setConfiguration(config);
          token = await authenticator.getToken();
          expect(token != null, isTrue);
          print(token);
        } else {
          config![FemApi.FEMAPI_KEY_TOKEN] = token;
        }
        femApi = FemApi();
        femApi!.setConfiguration(config);
      });
    });

    test('Test farms list', () async {
      var farmsList = await femApi!.getFarms();
      expect(farmsList.length, 1);
      for (var e in farmsList) {
        print(e.toJsonString());
      }
    });

    test('Test fields list', () async {
      var farmId = 1;
      List<Field> fieldsList = await femApi!.getFields(farmId);
      for (var field in fieldsList) {
        print(field.toJsonString());
      }
    });

    test('Test single field', () async {
      var farmId = 1;
      var fieldId = 1;
      List<Field> singleFieldsList =
          await femApi!.getFields(farmId, fieldId: fieldId);
      expect(singleFieldsList.length, 1);
      print(singleFieldsList[0].toJsonString());
    });

    test('Test field data', () async {
      var farmId = 1;
      var fieldId = 1;
      var error = <String, dynamic>{};
      List<ChartData> fieldData =
          await femApi!.getFieldData(farmId, fieldId, error: error);
      if (fieldData.isEmpty) {
        print(error);
      }
      for (ChartData chartData in fieldData) {
        print(chartData.toJsonString());
      }
    });

    test('Test field irrigations', () async {
      var farmId = 1;
      var fieldId = 1;
      var error = <String, dynamic>{};
      List<IrrigationData> irrigationData =
          await femApi!.getIrrigations(farmId, fieldId, error: error);
      if (irrigationData.isEmpty) {
        print(error);
      }
      for (IrrigationData irriData in irrigationData) {
        print(irriData.toJsonString());
      }
    });

    test('Test subfield', () async {
      var farmId = 1;
      var fieldId = 1;
      var error = <String, dynamic>{};
      List<SubField> subfieldData =
          await femApi!.getSubfield(farmId, fieldId, error: error);
      if (subfieldData.isEmpty) {
        print(error);
      }
      for (SubField row in subfieldData) {
        print(row.toJsonString());
      }
    });

    test('Test field rows', () async {
      var farmId = 1;
      var fieldId = 1;
      var error = <String, dynamic>{};
      List<FieldRow> rowData =
          await femApi!.getFieldRows(farmId, fieldId, error: error);
      if (rowData.isEmpty) {
        print(error);
      }
      for (FieldRow row in rowData) {
        print(row.toJsonString());
      }
    });

    test('Test row irrigations', () async {
      var farmId = 1;
      var fieldId = 1;
      var rowId = 1;
      var error = <String, dynamic>{};
      List<IrrigationData> irrigationData = await femApi!
          .getIrrigations(farmId, fieldId, rowId: rowId, error: error);
      if (irrigationData.isEmpty) {
        print(error);
      }
      for (IrrigationData irriData in irrigationData) {
        print(irriData.toJsonString());
      }
    });

    test('Test field plants', () async {
      var farmId = 1;
      var fieldId = 1;
      var error = <String, dynamic>{};
      List<FieldPlant> plantData =
          await femApi!.getFieldPlants(farmId, fieldId, error: error);
      if (plantData.isEmpty) {
        print(error);
      }
      for (FieldPlant plant in plantData) {
        print(plant.toJsonString());
      }
    });

    test('Test row plants', () async {
      var farmId = 1;
      var fieldId = 1;
      var rowId = 1;
      var error = <String, dynamic>{};
      List<FieldPlant> plantData =
          await femApi!.getFieldRowPlants(farmId, fieldId, rowId, error: error);
      if (plantData.isEmpty) {
        print(error);
      }
      for (FieldPlant plant in plantData) {
        print(plant.toJsonString());
      }
    });

    test('Test field images list', () async {
      var farmId = 1;
      var fieldId = 3;
      var error = <String, dynamic>{};
      List<FieldImage> images =
          await femApi!.getFieldImageIds(farmId, fieldId, error: error);
      if (images.isEmpty) {
        print(error);
      }
      for (FieldImage image in images) {
        print(image.id);
      }
    });

    test('Test field images url', () async {
      var farmId = 1;
      var fieldId = 3;

      var fieldImageUrl = femApi!.getFieldImageUrl(farmId, fieldId, 1);
      print(fieldImageUrl);
    });

    test('Test remote bands url', () async {
      List<RemoteBandData> bands = await femApi!.getRemoteBands();
      for (RemoteBandData band in bands) {
        print(band.name);
      }
    });

    test('Test remote sensors url', () async {
      List<RemoteSensor> sensors = await femApi!.getRemoteSensors();
      for (RemoteSensor sens in sensors) {
        print(sens.name);
      }
    });

    // test('Test field image', () async {
    //   var farmId = 1;
    //   var fieldId = 3;
    //   var imageId = 1;
    //   var error = <String, dynamic>{};
    //   String imageBase64 =
    //       await femApi!.getFieldImage(farmId, fieldId, imageId, error: error);
    //   if (imageBase64.isEmpty) {
    //     print(error);
    //   } else {
    //     print(imageBase64.substring(0, 30));
    //   }
    // });
  });
}

printJson(json) {
  JsonEncoder encoder = JsonEncoder.withIndent('  ');
  return encoder.convert(json);
}
