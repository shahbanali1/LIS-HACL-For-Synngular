import 'package:lis_desktop_app/models/sample_test_list.dart';

class SampleTestModel {
  String? message;
  int? statusCode;
  List<SampleTestList>? testSampleList;

  SampleTestModel({this.message, this.statusCode, this.testSampleList});

  SampleTestModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    if (json['testSampleList'] != null) {
      testSampleList = <SampleTestList>[];
      json['testSampleList'].forEach((v) {
        testSampleList!.add(SampleTestList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    if (testSampleList != null) {
      data['testSampleList'] = testSampleList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
