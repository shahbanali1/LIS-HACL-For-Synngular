class TestNameModel {
  String? message;
  int? statusCode;
  List<TestNameList>? testNameList;

  TestNameModel({this.message, this.statusCode, this.testNameList});

  TestNameModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    if (json['testNameList'] != null) {
      testNameList = <TestNameList>[];
      json['testNameList'].forEach((v) {
        testNameList!.add(TestNameList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    if (testNameList != null) {
      data['testNameList'] = testNameList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TestNameList {
  String? crmId;
  String? testName;

  TestNameList({this.crmId, this.testName});

  TestNameList.fromJson(Map<String, dynamic> json) {
    crmId = json['crmId'];
    testName = json['testName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['crmId'] = crmId;
    data['testName'] = testName;
    return data;
  }
}
