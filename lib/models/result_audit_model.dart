class ResultAuditModel {
  String? message;
  List<ResultAuditList>? resultAuditList;
  int? statusCode;

  ResultAuditModel({this.message, this.resultAuditList, this.statusCode});

  ResultAuditModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['resultAuditList'] != null) {
      resultAuditList = <ResultAuditList>[];
      json['resultAuditList'].forEach((v) {
        resultAuditList!.add(ResultAuditList.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (resultAuditList != null) {
      data['resultAuditList'] =
          resultAuditList!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}

class ResultAuditList {
  String? action;
  String? resultValue;
  int? updateDate;
  String? updatedBy;

  ResultAuditList(
      {this.action, this.resultValue, this.updateDate, this.updatedBy});

  DateTime getDateTime() {
    return DateTime.fromMillisecondsSinceEpoch(updateDate!);
  }

  ResultAuditList.fromJson(Map<String, dynamic> json) {
    action = json['action'];
    resultValue = json['resultValue'];
    updateDate = json['updateDate'];
    updatedBy = json['updatedBy'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['action'] = action;
    data['resultValue'] = resultValue;
    data['updateDate'] = updateDate;
    data['updatedBy'] = updatedBy;
    return data;
  }
}
