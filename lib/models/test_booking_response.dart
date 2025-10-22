import 'package:lis_desktop_app/models/patient.dart';

class TestBookingResponse {
  List<Patient>? patientList;
  String? message;
  int? statusCode;
  int? fromDate;
  int? toDate;
  int? pageSize;
  int? currentPage;
  int? totalElements;
  int? totalPages;

  TestBookingResponse(
      {this.patientList,
      this.message,
      this.statusCode,
      this.fromDate,
      this.toDate});

  TestBookingResponse.fromJson(Map<String, dynamic> json) {
    try {
      if (json['bookingTests'] != null) {
        patientList = <Patient>[];
        json['bookingTests'].forEach((v) {
          patientList!.add(Patient.fromJson(v));
        });
      }
      message = json['message'];
      statusCode = json['statusCode'];
      fromDate = json['fromDate'];
      toDate = json['toDate'];
      pageSize = json['pageSize'];
      currentPage = json['currentPage'];
      totalElements = json['totalElements'];
      totalPages = json['totalPages'];
    } catch (e) {
      // Handle the exception here
      print('An error occurred: $e');
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (patientList != null) {
      data['bookingTests'] = patientList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['fromDate'] = fromDate;
    data['toDate'] = toDate;
    data['pageSize'] = pageSize;
    data['currentPage'] = currentPage;
    data['totalElements'] = totalElements;
    data['totalPages'] = totalPages;
    return data;
  }
}
