import 'package:lis_desktop_app/models/patient_test.dart';
import 'package:lis_desktop_app/models/test_result.dart';

class IGRABulkTestAuthenticationModel {
  int? statusCode;
  String? message;
  List<GetBulkTests>? getBulkTests;

  IGRABulkTestAuthenticationModel(
      {this.statusCode, this.message, this.getBulkTests});

  IGRABulkTestAuthenticationModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    if (json['getBulkTests'] != null) {
      getBulkTests = <GetBulkTests>[];
      json['getBulkTests'].forEach((v) {
        getBulkTests!.add(GetBulkTests.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    if (getBulkTests != null) {
      data['getBulkTests'] = getBulkTests!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GetBulkTests {
  String? patientName;
  String? gender;
  String? age;
  int? dob;
  PatientTest? test;
  TestResult? result;

  GetBulkTests(
      {this.patientName,
      this.gender,
      this.age,
      this.dob,
      this.test,
      this.result});

  GetBulkTests.fromJson(Map<String, dynamic> json) {
    patientName = json['patientName'];
    gender = json['gender'];
    age = json['age'];
    dob = json['dob'];
    test = json['test'] != null ? PatientTest.fromJson(json['test']) : null;
    result =
        json['result'] != null ? TestResult.fromJson(json['result']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['patientName'] = patientName;
    data['gender'] = gender;
    data['age'] = age;
    data['dob'] = dob;
    if (test != null) {
      data['test'] = test!.toJson();
    }
    if (result != null) {
      data['result'] = result!.toJson();
    }
    return data;
  }
}
