import 'package:lis_desktop_app/models/patient.dart';

class DashboardPatientListResponse {
  List<Patient>? getBookingList;
  String? message;
  int? statusCode;

  DashboardPatientListResponse(
      {this.getBookingList, this.message, this.statusCode});

  DashboardPatientListResponse.fromJson(Map<String, dynamic> json) {
    if (json['getBookingList'] != null) {
      getBookingList = <Patient>[];
      json['getBookingList'].forEach((v) {
        getBookingList!.add(Patient.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (getBookingList != null) {
      data['getBookingList'] = getBookingList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
