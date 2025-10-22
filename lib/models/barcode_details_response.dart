import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/patient_test.dart';
import 'package:lis_desktop_app/models/test_result.dart';

class BarcodeDetailsResponse {
  List<TestAndResult>? bookingTestAndResult;
  String? message;
  Patient? patient;
  int? statusCode;

  BarcodeDetailsResponse(
      {this.bookingTestAndResult, this.message, this.patient, this.statusCode});

  BarcodeDetailsResponse.fromJson(Map<String, dynamic> json) {
    if (json['bookingTestAndResult'] != null) {
      bookingTestAndResult = <TestAndResult>[];
      json['bookingTestAndResult'].forEach((v) {
        bookingTestAndResult!.add(TestAndResult.fromJson(v));
      });
    }
    message = json['message'];
    patient =
        json['patient'] != null ? Patient.fromJson(json['patient']) : null;
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (bookingTestAndResult != null) {
      data['bookingTestAndResult'] =
          bookingTestAndResult!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    if (patient != null) {
      data['patient'] = patient!.toJson();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}
