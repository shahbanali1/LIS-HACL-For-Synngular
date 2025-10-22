import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';

class MasterTestAdapter extends TypeAdapter<MasterTest> {
  @override
  MasterTest read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return MasterTest.fromJson(jsonData);
  }

  @override
  int get typeId => 7;

  @override
  void write(BinaryWriter writer, MasterTest obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
