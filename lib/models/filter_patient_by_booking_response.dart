import 'package:lis_desktop_app/models/patient.dart';

class FilterPatientByBooking {
  Patient? patient;
  String? message;
  int? statusCode;

  FilterPatientByBooking({this.patient, this.message, this.statusCode});

  FilterPatientByBooking.fromJson(Map<String, dynamic> json) {
    patient = json['bookingTest'] != null
        ? Patient.fromJson(json['bookingTest'])
        : null;
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (patient != null) {
      data['bookingTest'] = patient!.toJson();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
