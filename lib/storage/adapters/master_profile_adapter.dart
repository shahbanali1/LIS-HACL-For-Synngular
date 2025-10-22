import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_profile.dart';

class MasterProfileAdapter extends TypeAdapter<MasterProfile> {
  @override
  MasterProfile read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return MasterProfile.fromJson(jsonData);
  }

  @override
  int get typeId => 10;

  @override
  void write(BinaryWriter writer, MasterProfile obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
