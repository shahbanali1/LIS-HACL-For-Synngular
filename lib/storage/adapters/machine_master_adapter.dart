import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/equipment_model.dart';

class MachineMasterAdapter extends TypeAdapter<MasterEquipment> {
  @override
  MasterEquipment read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return MasterEquipment.fromJson(jsonData);
  }

  @override
  int get typeId => 0;

  @override
  void write(BinaryWriter writer, MasterEquipment obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
