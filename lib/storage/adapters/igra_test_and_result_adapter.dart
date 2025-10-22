import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/igra_models/igra_bulk_test_authentication_model.dart';

class IgraTestAndResultAdapter extends TypeAdapter<GetBulkTests> {
  @override
  GetBulkTests read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return GetBulkTests.fromJson(jsonData);
  }

  @override
  int get typeId => 32;

  @override
  void write(BinaryWriter writer, GetBulkTests obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
