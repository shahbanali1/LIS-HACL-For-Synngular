import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_test_department.dart';

class DepartmentTestAdapter extends TypeAdapter<MasterTestDepartments> {
  @override
  MasterTestDepartments read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return MasterTestDepartments.fromJson(jsonData);
  }

  @override
  int get typeId => 12;

  @override
  void write(BinaryWriter writer, MasterTestDepartments obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
