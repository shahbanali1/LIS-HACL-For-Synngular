import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';

class TestAndResultAdapter extends TypeAdapter<TestAndResult> {
  @override
  TestAndResult read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return TestAndResult.fromJson(jsonData);
  }

  @override
  int get typeId => 39;

  @override
  void write(BinaryWriter writer, TestAndResult obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
