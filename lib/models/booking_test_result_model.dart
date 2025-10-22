import 'package:lis_desktop_app/models/test_result.dart';

class BookingTestResultModel {
  String? message;
  List<TestResult>? saveTestResultRequests;
  int? statusCode;

  BookingTestResultModel(
      {this.message, this.saveTestResultRequests, this.statusCode});

  BookingTestResultModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['getBookingTestResults'] != null) {
      saveTestResultRequests = <TestResult>[];
      json['getBookingTestResults'].forEach((v) {
        saveTestResultRequests!.add(TestResult.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (saveTestResultRequests != null) {
      data['getBookingTestResults'] =
          saveTestResultRequests!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}
