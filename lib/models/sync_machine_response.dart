import 'package:lis_desktop_app/models/lab_machine.dart';

class AnalyserListResponse {
  List<Analyser>? machineDataList;
  String? message;
  int? statusCode;

  AnalyserListResponse({this.machineDataList, this.message, this.statusCode});

  AnalyserListResponse.fromJson(Map<String, dynamic> json) {
    if (json['machineDataList'] != null) {
      machineDataList = <Analyser>[];
      json['machineDataList'].forEach((v) {
        machineDataList!.add(Analyser.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (machineDataList != null) {
      data['machineDataList'] =
          machineDataList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
