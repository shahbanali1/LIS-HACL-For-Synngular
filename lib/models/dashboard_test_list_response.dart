import 'package:lis_desktop_app/models/test_details_model.dart';

class DashboardTestListResponse {
  String? message;
  int? statusCode;
  List<TestDetails>? testDetailsList;

  DashboardTestListResponse(
      {this.message, this.statusCode, this.testDetailsList});

  DashboardTestListResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    if (json['testDetailsList'] != null) {
      testDetailsList = <TestDetails>[];
      json['testDetailsList'].forEach((v) {
        testDetailsList!.add(TestDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    if (testDetailsList != null) {
      data['testDetailsList'] =
          testDetailsList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
