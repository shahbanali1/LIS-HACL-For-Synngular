import 'package:lis_desktop_app/models/patient_test.dart';
import 'package:lis_desktop_app/models/test_result.dart';

class Patient {
  String? age;
  int? bookingDate;
  String? bookingId;
  String? customerId;
  String? departmentName;
  int? dob;
  String? emailId;
  String? firstName;
  String? gender;
  String? centerId;
  String? lastName;
  String? mobileNumber;
  String? orderId;
  String? orderNumber;
  String? patientId;
  String? status;
  List<PatientTest>? testList;
  List<TestResult>? resultList;
  List<String>? bookingAttachmentId;
  String? opdIpd;
  double _testPerformedProgress = 0.0;
  bool? _isLocalBooking = false;
  bool? fileAttached = false;
  bool? fileUploaded = false;
  String? fileExtension;
  String? localFilePath;
  bool? importantRemark;
  String? bookingRemark;
  int? totalTest = 0;
  int? totalReportResult = 0;
  String? registrationTypeName;
  int? blankResult = 0;
  int? authorizedResult = 0;
  String? reportStatus;
  String? barcode;
  String? centerName;
  int? createdAt;
  String? bookingAttachmentURL;

  Patient(
      {this.age,
      this.bookingDate,
      this.bookingId,
      this.customerId,
      this.departmentName,
      this.dob,
      this.emailId,
      this.firstName,
      this.gender,
      this.centerId,
      this.lastName,
      this.mobileNumber,
      this.orderId,
      this.orderNumber,
      this.patientId,
      this.testList,
      this.status = "P",
      String? opdIpd,
      this.bookingAttachmentId,
      this.registrationTypeName,
      this.blankResult,
      this.authorizedResult,
      this.reportStatus,
      this.barcode,
      this.centerName,
      this.createdAt,
      this.bookingAttachmentURL});

  void calcuale() {
    _testPerformedProgress = 0;

    totalReportResult ?? 0;
    totalTest ?? 0;

    if (totalReportResult! > 0) {
      _testPerformedProgress = totalReportResult! / totalTest!;
    }
  }

  String getGenderChar() {
    if (gender != null && gender!.isNotEmpty) {
      return gender!.substring(0, 1).toUpperCase();
    }
    return "O";
  }

  bool isLocalBooking() {
    if (_isLocalBooking == null) {
      return false;
    }

    return _isLocalBooking!;
  }

  void setLocalBooking(bool local) {
    _isLocalBooking = local;
  }

  int getTestPerformedCount() {
    return totalReportResult ?? 0;
  }

  double getTestPerformedProgress() {
    return _testPerformedProgress;
  }

  int getTotalTestCount() {
    return totalTest ?? 0;
  }

  DateTime getDateTime() {
    return DateTime.fromMillisecondsSinceEpoch(bookingDate!);
  }

  DateTime getReceiveDateTime() {
    return DateTime.fromMillisecondsSinceEpoch(createdAt!);
  }

  Patient.fromJson(Map<String, dynamic> json) {
    age = json['age'];
    bookingDate = json['bookingDate'];
    bookingId = json['bookingTestId'];
    customerId = json['customerId'];
    departmentName = json['departmentName'];
    dob = json['dob'];
    emailId = json['emailId'];
    firstName = json['firstName'];
    gender = json['gender'];
    centerId = json['labId'];
    lastName = json['lastName'];
    mobileNumber = json['mobileNumber'];
    orderId = json['orderId'];
    orderNumber = json['orderNumber'];
    patientId = json['patientId'];
    status = json['status'];
    opdIpd = json['opdIpd'];
    _isLocalBooking = json['isLocalBooking'];
    fileAttached = json['fileAttached'];
    fileExtension = json['fileExtension'];
    localFilePath = json['localFilePath'];
    fileUploaded = json['fileUploaded'];
    importantRemark = json["importantRemark"];
    bookingRemark = json["bookingRemark"];
    totalTest = json["totalTest"];
    totalReportResult = json["totalReportResult"];
    registrationTypeName = json["registrationTypeName"];
    blankResult = json["blankResult"];
    authorizedResult = json["authorizedResult"];
    reportStatus = json["reportStatus"];
    barcode = json['barcode'];
    centerName = json['centerName'];
    createdAt = json['createdAt'];
    bookingAttachmentURL = json['bookingAttachmentURL'];
    if (json['testList'] != null) {
      testList = <PatientTest>[];
      json['testList'].forEach((v) {
        testList!.add(PatientTest.fromJson(v));
      });
    }

    if (json['resultList'] != null) {
      resultList = <TestResult>[];
      json['resultList'].forEach((v) {
        var tr = TestResult.fromJson(v);
        resultList!.add(tr);
        // processTestResult(tr);
      });
    }

    if (json['bookingAttachmentId'] != null) {
      bookingAttachmentId = <String>[];
      json['bookingAttachmentId'].forEach((v) {
        bookingAttachmentId!.add(v);
      });
    }
  }

  // void processTestResult(TestResult testResultNew) {
  //   var testResultOld =
  //       TestResultStore().findByTestInfoId(testResultNew.testInfoId!);
  //   if (testResultOld.crmTestId == "-1" &&
  //       testResultNew.crmTestId != null &&
  //       testResultNew.resultId != null) {
  //     TestResultStore().addResult(testResultNew);
  //     return;
  //   }

  //   testResultOld.resultModifyDate = int.tryParse(
  //       testResultOld.resultModifyDate.toString().padRight(13, "0"));

  //   testResultNew.resultModifyDate = int.tryParse(
  //       testResultNew.resultModifyDate.toString().padRight(13, "0"));

  //   testResultNew.resultModifyDate ??= 0;
  //   testResultOld.resultModifyDate ??= 0;

  //   if (testResultNew.resultModifyDate! > testResultOld.resultModifyDate!) {
  //     TestResultStore().addResult(testResultNew);
  //   }
  // }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['age'] = age;
    data['bookingDate'] = bookingDate;
    data['bookingTestId'] = bookingId;
    data['customerId'] = customerId;
    data['departmentName'] = departmentName;
    data['dob'] = dob;
    data['emailId'] = emailId;
    data['firstName'] = firstName;
    data['gender'] = gender;
    data['labId'] = centerId;
    data['lastName'] = lastName;
    data['mobileNumber'] = mobileNumber;
    data['orderId'] = orderId;
    data['orderNumber'] = orderNumber;
    data['patientId'] = patientId;
    data['status'] = status;
    data['opdIpd'] = opdIpd;
    data['isLocalBooking'] = isLocalBooking();
    data['fileAttached'] = fileAttached;
    data['fileExtension'] = fileExtension;
    data['localFilePath'] = localFilePath;
    data['fileUploaded'] = fileUploaded;
    data['importantRemark'] = importantRemark;
    data['bookingRemark'] = bookingRemark;
    data["totalTest"] = totalTest;
    data["totalReportResult"] = totalReportResult;
    data["registrationTypeName"] = registrationTypeName;
    data["blankResult"] = blankResult;
    data["authorizedResult"] = authorizedResult;
    data["reportStatus"] = reportStatus;
    data['barcode'] = barcode;
    data['centerName'];
    data['createdAt'];
    data['bookingAttachmentURL'];

    if (testList != null) {
      data['testsList'] = testList!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}
