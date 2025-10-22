import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/sample_test_list.dart';

class SampleTestAdapter extends TypeAdapter<SampleTestList> {
  @override
  SampleTestList read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return SampleTestList.fromJson(jsonData);
  }

  @override
  int get typeId => 11;

  @override
  void write(BinaryWriter writer, SampleTestList obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
