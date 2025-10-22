import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';

class AnalyserAdapter extends TypeAdapter<Analyser> {
  @override
  Analyser read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return Analyser.fromJson(jsonData);
  }

  @override
  int get typeId => 1;

  @override
  void write(BinaryWriter writer, Analyser obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
