class PatientTest {
  String? analyserCode;
  String? analyserId;
  String? analyserName;
  String? analyserTestCode;
  String? analyserTestName;
  String? barCodeId;
  int? bookingTestDate;
  int? createdAt;
  String? labId;
  String? lisBookingInfoId;
  String? lisMasterTestDepartmentId;
  String? lisTestInformationId;
  bool? sentToLis;
  int? sequenceNumber;
  String? status;
  String? systemId;
  String? testId;
  String? testName;
  String? tranId;
  String? crmProfileId;

  PatientTest(
      {this.barCodeId,
      this.testId,
      this.lisTestInformationId,
      this.testName,
      this.status = "P",
      this.lisBookingInfoId});

  PatientTest.fromJson(Map<String, dynamic> json) {
    analyserCode = json['analyserCode'];
    analyserId = json['analyserId'];
    analyserName = json['analyserName'];
    analyserTestCode = json['analyserTestCode'];
    analyserTestName = json['analyserTestName'];
    barCodeId = json['barCodeId'];
    bookingTestDate = json['bookingTestDate'];
    createdAt = json['createdAt'];
    labId = json['labId'];
    lisBookingInfoId = json['lisBookingInfoId'];
    lisMasterTestDepartmentId = json['lisMasterTestDepartmentId'];
    lisTestInformationId = json['lisTestInformationId'];
    sentToLis = json['sentToLis'];
    sequenceNumber = json['sequenceNumber'];
    status = json['status'];
    systemId = json['systemId'];
    testId = json['testId'];
    testName = json['testName'];
    tranId = json['tranId'];
    crmProfileId = json['crmProfileId'];
    // if (json["testResult"] != null) {
    //   var testResultNew = TestResult.fromJson(json["testResult"]);
    //   var testResultOld = TestResultStore().findByTestInfoId(testInfoId!);
    //   if (testResultOld.crmTestId == "-1" &&
    //       (testResultNew.crmTestId == null || testResultNew.resultId == null)) {
    //     var testResultNew = TestResult(crmTestId!,
    //         resultId: const Uuid().v4(),
    //         testInfoId: testInfoId!,
    //         testBookingId: bookingId!,
    //         barCode: barCodeId,
    //         department: masterTestDepartmentId,
    //         testName: testName);

    //     testResultNew.approvedByDoctor = false;
    //     testResultNew.analyserId = analyserId;
    //     testResultNew.analyserName = analyserName;
    //     testResultNew.analyserTestCode = analyserTestCode;
    //     testResultNew.analyserTestName = analyserTestName;

    //     TestResultStore().addResult(testResultNew);
    //     return;
    //   }

    //   if (testResultOld.crmTestId != "-1") {
    //     testResultOld.resultModifyDate = int.tryParse(
    //         testResultOld.resultModifyDate.toString().padRight(13, "0"));

    //     testResultNew.resultModifyDate = int.tryParse(
    //         testResultNew.resultModifyDate.toString().padRight(13, "0"));

    //     testResultNew.resultModifyDate ??= 0;
    //     testResultOld.resultModifyDate ??= 0;

    //     if (testResultNew.resultModifyDate! > testResultOld.resultModifyDate!) {
    //       TestResultStore().addResult(testResultNew);
    //     }
    //   } else {
    //     TestResultStore().addResult(testResultNew);
    //   }
    // } else {
    //   var testResultNew = TestResult(crmTestId!,
    //       resultId: const Uuid().v4(),
    //       testInfoId: testInfoId!,
    //       testBookingId: bookingId!,
    //       barCode: barCodeId,
    //       department: masterTestDepartmentId,
    //       testName: testName);

    //   testResultNew.approvedByDoctor = false;
    //   testResultNew.analyserId = analyserId;
    //   testResultNew.analyserName = analyserName;
    //   testResultNew.analyserTestCode = analyserTestCode;
    //   testResultNew.analyserTestName = analyserTestName;
    //   TestResultStore().addResult(testResultNew);
    // }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['analyserCode'] = analyserCode;
    data['analyserId'] = analyserId;
    data['analyserName'] = analyserName;
    data['analyserTestCode'] = analyserTestCode;
    data['analyserTestName'] = analyserTestName;
    data['barCodeId'] = barCodeId;
    data['bookingTestDate'] = bookingTestDate;
    data['createdAt'] = createdAt;
    data['labId'] = labId;
    data['lisBookingInfoId'] = lisBookingInfoId;
    data['lisMasterTestDepartmentId'] = lisMasterTestDepartmentId;
    data['lisTestInformationId'] = lisTestInformationId;
    data['testInfoId'] = lisTestInformationId;
    data['sentToLis'] = sentToLis;
    data['sequenceNumber'] = sequenceNumber;
    data['status'] = status;
    data['systemId'] = systemId;
    data['testId'] = testId;
    data['crmTestId'] = testId;
    data['testName'] = testName;
    data['tranId'] = tranId;
    data['crmProfileId'] = crmProfileId;
    return data;
  }
}
