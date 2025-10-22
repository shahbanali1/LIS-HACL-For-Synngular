class HistoCytoAuditModel {
  int? statusCode;
  String? message;
  List<LisOptionalTestResultAuditDataList>? lisOptionalTestResultAuditDataList;

  HistoCytoAuditModel(
      {this.statusCode, this.message, this.lisOptionalTestResultAuditDataList});

  HistoCytoAuditModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    if (json['lisOptionalTestResultAuditDataList'] != null) {
      lisOptionalTestResultAuditDataList =
          <LisOptionalTestResultAuditDataList>[];
      json['lisOptionalTestResultAuditDataList'].forEach((v) {
        lisOptionalTestResultAuditDataList!
            .add(LisOptionalTestResultAuditDataList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    if (lisOptionalTestResultAuditDataList != null) {
      data['lisOptionalTestResultAuditDataList'] =
          lisOptionalTestResultAuditDataList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class LisOptionalTestResultAuditDataList {
  String? fullName;
  String? biopsyNo;
  int? noOfBlock;
  int? noOfSlides;
  int? savedAt;

  LisOptionalTestResultAuditDataList(
      {this.fullName,
      this.biopsyNo,
      this.noOfBlock,
      this.noOfSlides,
      this.savedAt});

  LisOptionalTestResultAuditDataList.fromJson(Map<String, dynamic> json) {
    fullName = json['fullName'];
    biopsyNo = json['biopsyNo'];
    noOfBlock = json['noOfBlock'];
    noOfSlides = json['noOfSlides'];
    savedAt = json['savedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fullName'] = fullName;
    data['biopsyNo'] = biopsyNo;
    data['noOfBlock'] = noOfBlock;
    data['noOfSlides'] = noOfSlides;
    data['savedAt'] = savedAt;
    return data;
  }
}
