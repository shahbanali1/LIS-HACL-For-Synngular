import 'package:lis_desktop_app/models/system_test.dart';

class ResponseWrapperSystemTest {
  String? message;
  int? statusCode;
  List<TestForAnalyser>? systemTestList;

  ResponseWrapperSystemTest(
      {this.message, this.statusCode, this.systemTestList});

  ResponseWrapperSystemTest.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    if (json['systemTestList'] != null) {
      systemTestList = <TestForAnalyser>[];
      json['systemTestList'].forEach((v) {
        systemTestList!.add(TestForAnalyser.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    if (systemTestList != null) {
      data['systemTestList'] = systemTestList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
