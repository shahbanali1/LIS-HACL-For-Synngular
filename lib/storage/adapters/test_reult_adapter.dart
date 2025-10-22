import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/test_result.dart';

class TestResultAdapter extends TypeAdapter<TestResult> {
  @override
  TestResult read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return TestResult.fromJson(jsonData);
  }

  @override
  int get typeId => 35;

  @override
  void write(BinaryWriter writer, TestResult obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
