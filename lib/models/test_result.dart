import 'dart:ui';

class TestResult {
  String? testBookingId;
  String? testInfoId;
  String? analyserId;
  String? analyserName;
  String? analyserTestCode;
  String? analyserTestName;
  String? analyserValue;
  int? approvedAt;
  String? approvedBy;
  String? approvedByCrmId;
  bool? approvedByDoctor;
  int? approvedDate;
  String? barCode;
  String? bookingTestId;
  String? commentHtml;
  String? commentJson;
  String? comments;
  String? crmTestCode;
  String? department;
  String? displayReading;
  int? endTestDate;
  String? isAuthorized;
  String? lisCenterId;
  int? printDate;
  int? printSequence;
  String? printedBy;
  String? profileCode;
  String? publishedBy;
  String? repeatedReason;
  String? reportedByUser;
  int? resultDateTime;
  int? resultFlag;
  String? resultId;
  int? resultModifyDate;
  bool? resultPrinted;
  int? resultPublishDate;
  bool? resultPublished;
  double? resultRangeFrom;
  double? resultRangeTo;
  String? resultStatus;
  String? resultType;
  String? resultUnit;
  String? resultValue;
  String? resultValueHtml;
  String? resultValueJson;
  bool? saveResult;
  int? savedAt;
  String? savedBy;
  String? savedByCrmId;
  int? sentAtCrm;
  bool? sentToCrm;
  int? startTestDate;
  String? tableJson;
  String? technique;
  String? testMethod;
  String? testName;
  int? testResultDate;
  String? testValueRangeId;
  String? updatedBy;
  bool isSelected = false;
  Color? color;
  bool? isAbnormal;
  bool isBlankAuthenticate = false;
  bool isReadOnly = false;
  String? crmTestId;
  String? resultBoxType;

  TestResult(
    this.crmTestId, {
    required this.testBookingId,
    required this.testInfoId,
    required this.barCode,
    required this.department,
    required this.testName,
    required this.resultId,
  });

  TestResult.fromJson(Map<String, dynamic> json) {
    analyserId = json['analyserId'];
    analyserName = json['analyserName'];
    analyserTestCode = json['analyserTestCode'];
    analyserTestName = json['analyserTestName'];
    analyserValue = json['analyserValue'];
    approvedAt = json['approvedAt'];
    approvedBy = json['approvedBy'];
    approvedByCrmId = json['approvedByCrmId'];
    approvedByDoctor = json['approvedByDoctor'];
    approvedDate = json['approvedDate'];
    barCode = json['barCode'];
    bookingTestId = json['bookingTestId'];
    commentHtml = json['commentHtml'];
    commentJson = json['commentJson'];
    comments = json['comments'];
    crmTestCode = json['crmTestCode'];
    department = json['department'];
    displayReading = json['displayReading'];
    endTestDate = json['endTestDate'];
    isAuthorized = json['isAuthorized'];
    lisCenterId = json['lisCenterId'];
    printDate = json['printDate'];
    printSequence = json['printSequence'];
    printedBy = json['printedBy'];
    profileCode = json['profileCode'];
    publishedBy = json['publishedBy'];
    repeatedReason = json['repeatedReason'];
    reportedByUser = json['reportedByUser'];
    resultDateTime = json['resultDateTime'];
    resultFlag = json['resultFlag'];
    resultId = json['resultId'];
    resultModifyDate = json['resultModifyDate'];
    resultPrinted = json['resultPrinted'];
    resultPublishDate = json['resultPublishDate'];
    resultPublished = json['resultPublished'];
    resultRangeFrom = json['resultRangeFrom'];
    resultRangeTo = json['resultRangeTo'];
    resultStatus = json['resultStatus'];
    resultType = json['resultType'];
    resultUnit = json['resultUnit'];
    resultValue = json['resultValue'];
    resultValueHtml = json['resultValueHtml'];
    resultValueJson = json['resultValueJson'];
    saveResult = json['saveResult'];
    savedAt = json['savedAt'];
    savedBy = json['savedBy'];
    savedByCrmId = json['savedByCrmId'];
    sentAtCrm = json['sentAtCrm'];
    sentToCrm = json['sentToCrm'];
    startTestDate = json['startTestDate'];
    tableJson = json['tableJson'];
    technique = json['technique'];
    testInfoId = json['testInfoId'];
    testMethod = json['testMethod'];
    testName = json['testName'];
    testResultDate = json['testResultDate'];
    testValueRangeId = json['testValueRangeId'];
    updatedBy = json['updatedBy'];
    isSelected = json['isSelected'] ?? false;
    resultBoxType = json['resultBoxType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['analyserId'] = analyserId;
    data['analyserName'] = analyserName;
    data['analyserTestCode'] = analyserTestCode;
    data['analyserTestName'] = analyserTestName;
    data['analyserValue'] = analyserValue;
    data['approvedAt'] = approvedAt;
    data['approvedBy'] = approvedBy;
    data['approvedByCrmId'] = approvedByCrmId;
    data['approvedByDoctor'] = approvedByDoctor;
    data['approvedDate'] = approvedDate;
    data['barCode'] = barCode;
    data['bookingTestId'] = bookingTestId;
    data['commentHtml'] = commentHtml;
    data['commentJson'] = commentJson;
    data['comments'] = comments;
    data['crmTestCode'] = crmTestCode;
    data['department'] = department;
    data['displayReading'] = displayReading;
    data['endTestDate'] = endTestDate;
    data['isAuthorized'] = isAuthorized;
    data['lisCenterId'] = lisCenterId;
    data['printDate'] = printDate;
    data['printSequence'] = printSequence;
    data['printedBy'] = printedBy;
    data['profileCode'] = profileCode;
    data['publishedBy'] = publishedBy;
    data['repeatedReason'] = repeatedReason;
    data['reportedByUser'] = reportedByUser;
    data['resultDateTime'] = resultDateTime;
    data['resultFlag'] = resultFlag;
    data['resultId'] = resultId;
    data['resultModifyDate'] = resultModifyDate;
    data['resultPrinted'] = resultPrinted;
    data['resultPublishDate'] = resultPublishDate;
    data['resultPublished'] = resultPublished;
    data['resultRangeFrom'] = resultRangeFrom;
    data['resultRangeTo'] = resultRangeTo;
    data['resultStatus'] = resultStatus;
    data['resultType'] = resultType;
    data['resultUnit'] = resultUnit;
    data['resultValue'] = resultValue;
    data['resultValueHtml'] = resultValueHtml;
    data['resultValueJson'] = resultValueJson;
    data['saveResult'] = saveResult;
    data['savedAt'] = savedAt;
    data['savedBy'] = savedBy;
    data['savedByCrmId'] = savedByCrmId;
    data['sentAtCrm'] = sentAtCrm;
    data['sentToCrm'] = sentToCrm;
    data['startTestDate'] = startTestDate;
    data['tableJson'] = tableJson;
    data['technique'] = technique;
    data['testInfoId'] = testInfoId;
    data['testMethod'] = testMethod;
    data['testName'] = testName;
    data['testResultDate'] = testResultDate;
    data['testValueRangeId'] = testValueRangeId;
    data['updatedBy'] = updatedBy;
    data['isSelected'] = isSelected;
    data['resultBoxType'] = resultBoxType;
    return data;
  }

  bool isSavedOnCrm() {
    saveResult ??= false;
    return saveResult!;
  }

  void setSavedOnCrm(bool saved) {
    saveResult = saved;
    if (!saved) {
      approvedByDoctor = false;
    }
  }
}
