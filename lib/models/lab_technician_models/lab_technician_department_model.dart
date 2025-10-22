class LabTechnicianDepartmentModel {
  String? message;
  int? statusCode;
  List<DepartmentNameList>? testNameList;

  LabTechnicianDepartmentModel(
      {this.message, this.statusCode, this.testNameList});

  LabTechnicianDepartmentModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    if (json['testNameList'] != null) {
      testNameList = <DepartmentNameList>[];
      json['testNameList'].forEach((v) {
        testNameList!.add(DepartmentNameList.fromJson(v));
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

class DepartmentNameList {
  String? crmId;
  String? testName;

  DepartmentNameList({this.crmId, this.testName});

  DepartmentNameList.fromJson(Map<String, dynamic> json) {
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
