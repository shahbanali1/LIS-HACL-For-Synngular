import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/test_details_model.dart';

class WorkListModel {
  List<Patient>? patientList;
  String? message;
  int? totalPatient;
  int? statusCode;
  int? testCount;
  List<TestDetails>? testDetails;
  int? testPendingCount;
  int? testResultCount;
  int? patientPending;
  int? totalEmergency;
  int? totalIPD;
  int? totalOPD;
  int? testNotSaveCount;

  WorkListModel({
    this.patientList,
    this.message,
    this.totalPatient,
    this.statusCode,
    this.testCount,
    this.testDetails,
    this.testPendingCount,
    this.testResultCount,
    this.patientPending,
    this.totalEmergency,
    this.totalIPD,
    this.totalOPD,
    this.testNotSaveCount,
  });

  WorkListModel.fromJson(Map<String, dynamic> json) {
    try {
      if (json['bookingTests'] != null) {
        patientList = <Patient>[];
        json['bookingTests'].forEach((v) {
          patientList!.add(Patient.fromJson(v));
        });
      }
      message = json['message'];
      totalPatient = json['totalPatient'];
      statusCode = json['statusCode'];
      testCount = json['testCount'];
      if (json['testDetails'] != null) {
        testDetails = <TestDetails>[];
        json['testDetails'].forEach((v) {
          testDetails!.add(TestDetails.fromJson(v));
        });
      }
      testPendingCount = json['testPendingCount'];
      testResultCount = json['testResultCount'];
      patientPending = json['patientPending'];
      totalEmergency = json['totalEmergency'];
      totalIPD = json['totalIPD'];
      totalOPD = json['totalOPD'];
      testNotSaveCount = json['testNotSaveCount'];
    } catch (e) {
      print('An error occurred: $e');
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (patientList != null) {
      data['bookingTests'] = patientList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['totalPatient'] = totalPatient;
    data['statusCode'] = statusCode;
    data['testCount'] = testCount;
    if (testDetails != null) {
      data['testDetails'] = testDetails!.map((v) => v.toJson()).toList();
    }
    data['testPendingCount'] = testPendingCount;
    data['testResultCount'] = testResultCount;
    data['patientPending'] = patientPending;
    data['totalEmergency'] = totalEmergency;
    data['totalIPD'] = totalIPD;
    data['totalOPD'] = totalOPD;
    data['testNotSaveCount'] = testNotSaveCount;
    return data;
  }
}
