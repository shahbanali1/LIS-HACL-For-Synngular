class PatientHistoryResultModel {
  String? message;
  List<ResultTestList>? resultTestList;
  int? statusCode;

  PatientHistoryResultModel(
      {this.message, this.resultTestList, this.statusCode});

  PatientHistoryResultModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['resultTestList'] != null) {
      resultTestList = <ResultTestList>[];
      json['resultTestList'].forEach((v) {
        resultTestList!.add(ResultTestList.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (resultTestList != null) {
      data['resultTestList'] = resultTestList!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}

class ResultTestList {
  String? testName;
  String? value;

  ResultTestList({this.testName, this.value});

  ResultTestList.fromJson(Map<String, dynamic> json) {
    testName = json['testName'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['testName'] = testName;
    data['value'] = value;
    return data;
  }
}
