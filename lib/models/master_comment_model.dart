import 'package:lis_desktop_app/models/master_comments.dart';

class MasterCommentModel {
  List<MasterComment>? masterComments;
  String? message;
  int? statusCode;
  String? masterCommentId;

  MasterCommentModel(
      {this.masterComments,
      this.message,
      this.statusCode,
      this.masterCommentId});

  MasterCommentModel.fromJson(Map<String, dynamic> json) {
    if (json['masterComments'] != null) {
      masterComments = <MasterComment>[];
      json['masterComments'].forEach((v) {
        masterComments!.add(MasterComment.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
    masterCommentId = json['masterCommentId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (masterComments != null) {
      data['masterComments'] = masterComments!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['masterCommentId'] = masterCommentId;
    return data;
  }
}
