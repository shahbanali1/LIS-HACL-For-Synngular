import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_interpretation.dart';

class MasterInterpretationAdapter extends TypeAdapter<MasterInterpretation> {
  @override
  MasterInterpretation read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return MasterInterpretation.fromJson(jsonData);
  }

  @override
  int get typeId => 9;

  @override
  void write(BinaryWriter writer, MasterInterpretation obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
