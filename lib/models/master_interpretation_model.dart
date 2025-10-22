import 'package:lis_desktop_app/models/master_interpretation.dart';

class MasterInterpretationModel {
  List<MasterInterpretation>? interpretations;
  String? message;
  int? statusCode;
  String? interpretationId;

  MasterInterpretationModel(
      {this.interpretations,
      this.message,
      this.statusCode,
      this.interpretationId});

  MasterInterpretationModel.fromJson(Map<String, dynamic> json) {
    if (json['interpretations'] != null) {
      interpretations = <MasterInterpretation>[];
      json['interpretations'].forEach((v) {
        interpretations!.add(MasterInterpretation.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
    interpretationId = json['interpretationId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (interpretations != null) {
      data['interpretations'] =
          interpretations!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['interpretationId'] = interpretationId;
    return data;
  }
}
