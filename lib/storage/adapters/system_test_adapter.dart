import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/system_test.dart';

class SystemTestAdapter extends TypeAdapter<TestForAnalyser> {
  @override
  TestForAnalyser read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return TestForAnalyser.fromJson(jsonData);
  }

  @override
  int get typeId => 2;

  @override
  void write(BinaryWriter writer, TestForAnalyser obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
