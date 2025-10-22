class CytoHistoModel {
  LisOptionalTestResult? lisOptionalTestResult;
  String? message;
  int? statusCode;

  CytoHistoModel({this.lisOptionalTestResult, this.message, this.statusCode});

  CytoHistoModel.fromJson(Map<String, dynamic> json) {
    lisOptionalTestResult = json['lisOptionalTestResult'] != null
        ? LisOptionalTestResult.fromJson(json['lisOptionalTestResult'])
        : null;
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (lisOptionalTestResult != null) {
      data['lisOptionalTestResult'] = lisOptionalTestResult!.toJson();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}

class LisOptionalTestResult {
  bool? active;
  String? biopsyNo;
  String? bookingInfoId;
  String? lisOptionalTestResultId;
  int? noOfBlock;
  int? noOfSalid;
  int? savedAt;
  String? savedBy;
  String? testInfoId;
  int? updatedAt;
  String? updatedBy;

  LisOptionalTestResult(
      {this.active,
      this.biopsyNo,
      this.bookingInfoId,
      this.lisOptionalTestResultId,
      this.noOfBlock,
      this.noOfSalid,
      this.savedAt,
      this.savedBy,
      this.testInfoId,
      this.updatedAt,
      this.updatedBy});

  LisOptionalTestResult.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    biopsyNo = json['biopsyNo'];
    bookingInfoId = json['bookingInfoId'];
    lisOptionalTestResultId = json['lisOptionalTestResultId'];
    noOfBlock = json['noOfBlock'];
    noOfSalid = json['noOfSalid'];
    savedAt = json['savedAt'];
    savedBy = json['savedBy'];
    testInfoId = json['testInfoId'];
    updatedAt = json['updatedAt'];
    updatedBy = json['updatedBy'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['biopsyNo'] = biopsyNo;
    data['bookingInfoId'] = bookingInfoId;
    data['lisOptionalTestResultId'] = lisOptionalTestResultId;
    data['noOfBlock'] = noOfBlock;
    data['noOfSalid'] = noOfSalid;
    data['savedAt'] = savedAt;
    data['savedBy'] = savedBy;
    data['testInfoId'] = testInfoId;
    data['updatedAt'] = updatedAt;
    data['updatedBy'] = updatedBy;
    return data;
  }
}
