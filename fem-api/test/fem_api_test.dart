import 'dart:convert';

import 'package:fem_api/fem_api.dart';
import 'package:test/test.dart';

void main() {
  group('Tests for the FEM API', () {
    String? token = "ada96093a1732c71b1135897358ad6e2cff131e5";
    Map? config;
    FemApi? femApi;
    setUpAll(() {
      return Future(() async {
        config = {
          FemApi.FEMAPI_KEY_USERNAME: "your user",
          FemApi.FEMAPI_KEY_PASSWORD: "your pwd",
          FemApi.FEMAPI_KEY_BASEURL: "https://yourserverhere/",
        };

        if (token == null) {
          var authenticator = TokenAuthentication();
          authenticator.setConfiguration(config);
          token = await authenticator.getToken();
          expect(token != null, isTrue);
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

    test('Test field rows', () async {
      var farmId = 1;
      var fieldId = 1;
      var error = <String, dynamic>{};
      List<RowField> rowData =
          await femApi!.getFieldsRows(farmId, fieldId, error: error);
      if (rowData.isEmpty) {
        print(error);
      }
      for (RowField row in rowData) {
        print(row.toJsonString());
      }
    });
  });
}

printJson(json) {
  JsonEncoder encoder = JsonEncoder.withIndent('  ');
  return encoder.convert(json);
}
