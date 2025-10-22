class SaveTestResultRequest {
  String? analyserId;
  String? analyserTestCode;
  String? analyserTestName;
  String? barCode;
  String? comments;
  String? crmTestCode;
  String? displayReading;
  String? docsUrl;
  int? endTestDate;
  String? profileCode;
  String? repeatedReason;
  int? resultFlag;
  String? resultId;
  double? resultRangeFrom;
  double? resultRangeTo;
  String? resultType;
  String? resultUnit;
  String? resultValue;
  String? resultValueHtml;
  String? resultValueJson;
  int? startTestDate;
  String? centerId;
  String? technique;
  String? testBookingId;
  String? testInfoId;
  String? testName;
  int? testResultDate;
  String? testValueRangeId;
  String? analyserValue;
  String? analyserName;

  String? commentsHtml;

  String? commentsJson;
  String? tableJson;
  String? rejectedSampleStatus;

  SaveTestResultRequest(
      {this.analyserId,
      this.analyserTestCode,
      this.analyserTestName,
      this.barCode,
      this.comments,
      this.crmTestCode,
      this.displayReading,
      this.docsUrl,
      this.endTestDate,
      this.profileCode,
      this.repeatedReason,
      this.resultFlag,
      this.resultId,
      this.resultRangeFrom,
      this.resultRangeTo,
      this.resultType,
      this.resultUnit,
      this.resultValue,
      this.startTestDate,
      this.centerId,
      this.technique,
      this.testBookingId,
      this.testInfoId,
      this.testName,
      this.testResultDate,
      this.testValueRangeId,
      this.rejectedSampleStatus});

  SaveTestResultRequest.fromJson(Map<String, dynamic> json) {
    analyserId = json['analyserId'];
    analyserTestCode = json['analyserTestCode'];
    analyserTestName = json['analyserTestName'];
    barCode = json['barCode'];
    comments = json['comments'];
    crmTestCode = json['crmTestCode'];
    displayReading = json['displayReading'];
    docsUrl = json['docsUrl'];
    endTestDate = json['endTestDate'];
    profileCode = json['profileCode'];
    repeatedReason = json['repeatedReason'];
    resultFlag = json['resultFlag'];
    resultId = json['resultId'];
    resultRangeFrom = json['resultRangeFrom'];
    resultRangeTo = json['resultRangeTo'];
    resultType = json['resultType'];
    resultUnit = json['resultUnit'];
    resultValue = json['resultValue'];
    resultValueHtml = json['resultValueHtml'];
    resultValueJson = json['resultValueJson'];
    startTestDate = json['startTestDate'];
    centerId = json['centerId'];
    technique = json['technique'];
    testBookingId = json['testBookingId'];
    testInfoId = json['testInfoId'];
    testName = json['testName'];
    testResultDate = json['testResultDate'];
    testValueRangeId = json['testValueRangeId'];
    analyserValue = json['analyserValue'];
    analyserName = json['analyserName'];
    commentsHtml = json['commentHtml'];
    commentsJson = json['commentJson'];
    tableJson = json['tableJson'];
    rejectedSampleStatus = json[rejectedSampleStatus];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['analyserId'] = analyserId;
    data['analyserTestCode'] = analyserTestCode;
    data['analyserTestName'] = analyserTestName;
    data['barCode'] = barCode;
    data['comments'] = comments;
    data['crmTestCode'] = crmTestCode;
    data['displayReading'] = displayReading;
    data['docsUrl'] = docsUrl;
    data['endTestDate'] = endTestDate;
    data['profileCode'] = profileCode;
    data['repeatedReason'] = repeatedReason;
    data['resultFlag'] = resultFlag;
    data['resultId'] = resultId;
    data['resultRangeFrom'] = resultRangeFrom;
    data['resultRangeTo'] = resultRangeTo;
    data['resultType'] = resultType;
    data['resultUnit'] = resultUnit;
    data['resultValue'] = resultValue;
    data['resultValueHtml'] = resultValueHtml;
    data['resultValueJson'] = resultValueJson;
    data['startTestDate'] = startTestDate;
    data['centerId'] = centerId;
    data['technique'] = technique;
    data['testBookingId'] = testBookingId;
    data['testInfoId'] = testInfoId;
    data['testName'] = testName;
    data['testResultDate'] = testResultDate;
    data['testValueRangeId'] = testValueRangeId;
    data["analyserValue"] = analyserValue;
    data["analyserName"] = analyserName;
    data["commentHtml"] = commentsHtml;
    data["commentJson"] = commentsJson;
    data["tableJson"] = tableJson;
    data["rejectedSampleStatus"] = rejectedSampleStatus;
    return data;
  }
}
