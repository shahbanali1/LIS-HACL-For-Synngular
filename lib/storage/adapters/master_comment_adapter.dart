import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_comments.dart';

class MasterCommentAdapter extends TypeAdapter<MasterComment> {
  @override
  MasterComment read(BinaryReader reader) {
    Map<String, dynamic> jsonData = jsonDecode(reader.readString());
    return MasterComment.fromJson(jsonData);
  }

  @override
  int get typeId => 8;

  @override
  void write(BinaryWriter writer, MasterComment obj) {
    String jsonData = jsonEncode(obj.toJson());
    writer.writeString(jsonData);
  }
}
