class TestWiseReportModel {
  String? message;
  List<Reports>? reports;
  int? statusCode;
  bool? testVerifyStatus;

  TestWiseReportModel(
      {this.message, this.reports, this.statusCode, this.testVerifyStatus});

  TestWiseReportModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['reports'] != null) {
      reports = <Reports>[];
      json['reports'].forEach((v) {
        reports!.add(Reports.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
    testVerifyStatus = json['testVerifyStatus'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (reports != null) {
      data['reports'] = reports!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    data['testVerifyStatus'] = testVerifyStatus;
    return data;
  }
}

class Reports {
  String? age;
  int? bookingDate;
  String? firstName;
  String? lastName;
  String? mobileNumber;
  String? hmisNumber;
  String? registrationTypeName;
  String? resultValue;
  String? testName;
  int? ageTimestamp;
  String? gender;
  bool? approvedByDoctor;
  String? centerName;
  String? crmTestId;

  Reports(
      {this.age,
      this.bookingDate,
      this.firstName,
      this.lastName,
      this.mobileNumber,
      this.hmisNumber,
      this.registrationTypeName,
      this.resultValue,
      this.testName,
      this.ageTimestamp,
      this.gender,
      this.approvedByDoctor,
      this.centerName,
      this.crmTestId});

  Reports.fromJson(Map<String, dynamic> json) {
    age = json['age'];
    bookingDate = json['bookingDate'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobileNumber = json['mobileNumber'];
    hmisNumber = json['hmisNumber'];
    registrationTypeName = json['registrationTypeName'];
    resultValue = json['resultValue'];
    testName = json['testName'];
    ageTimestamp = json['ageTimestamp'];
    gender = json['gender'];
    approvedByDoctor = json['approvedByDoctor'];
    centerName = json['centerName'];
    crmTestId = json['crmTestId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['age'] = age;
    data['bookingDate'] = bookingDate;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobileNumber'] = mobileNumber;
    data['hmisNumber'] = hmisNumber;
    data['registrationTypeName'] = registrationTypeName;
    data['resultValue'] = resultValue;
    data['testName'] = testName;
    data['ageTimestamp'] = ageTimestamp;
    data['gender'] = gender;
    data['approvedByDoctor'] = approvedByDoctor;
    data['centerName'] = centerName;
    data['crmTestId'] = crmTestId;

    return data;
  }
}
