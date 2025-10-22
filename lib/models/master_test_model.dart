import 'package:lis_desktop_app/models/test_help_value.dart';
import 'package:lis_desktop_app/models/test_value_range.dart';

class MasterTestModel {
  List<MasterTest>? masterTestList;
  String? message;
  int? statusCode;
  String? lisLabTestId;

  MasterTestModel(
      {this.masterTestList, this.message, this.statusCode, this.lisLabTestId});

  MasterTestModel.fromJson(Map<String, dynamic> json) {
    if (json['masterTestList'] != null) {
      masterTestList = <MasterTest>[];
      json['masterTestList'].forEach((v) {
        masterTestList!.add(MasterTest.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
    lisLabTestId = json['lisLabTestId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (masterTestList != null) {
      data['masterTestList'] = masterTestList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['lisLabTestId'] = lisLabTestId;

    return data;
  }
}

class MasterTest {
  bool? active;
  int? createdAt;
  String? crmTestId;
  String? groupId;
  bool? manualTest;
  String? masterTestId;
  String? resultType;
  String? shortName;
  String? testFor;
  String? testName;
  String? testOrProfile;
  String? testSampleId;
  List<TestValueRange>? testValueRange;
  String? unit;
  String? technique;
  String? masterTestDepartmentId;
  List<TestHelpValue>? testHelpValue;
  String? resultFormula;
  bool? blankAuthorize;
  bool? dependentTest;
  String? dependentOnTestId;
  String? description;
  String? oem;
  String? resultBoxType;

  MasterTest({
    this.active,
    this.createdAt,
    this.crmTestId,
    this.groupId,
    this.manualTest,
    this.masterTestId,
    this.resultType,
    this.shortName,
    this.testFor,
    this.testName,
    this.testOrProfile,
    this.testSampleId,
    this.masterTestDepartmentId,
    this.blankAuthorize,
    this.dependentTest,
    this.dependentOnTestId,
    this.description,
    this.oem,
    this.resultBoxType,
  });

  MasterTest.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    createdAt = json['createdAt'];
    crmTestId = json['crmTestId'];
    groupId = json['groupId'];
    manualTest = json['manualTest'];
    masterTestId = json['masterTestId'];
    resultType = json['resultType'];
    shortName = json['shortName'];
    testFor = json['testFor'];
    testName = json['testName'];
    testOrProfile = json['testOrProfile'];
    testSampleId = json['testSampleId'];
    unit = json['unit'];
    technique = json['technique'];
    masterTestDepartmentId = json['masterTestDepartmentId'];
    resultFormula = json['resultFormula'];
    blankAuthorize = json['blankAuthorize'];
    dependentTest = json['dependentTest'];
    dependentOnTestId = json['dependentOnTestId'];
    description = json['description'];
    oem = json['oem'];
    resultBoxType = json['resultBoxType'];

    if (json['testValueRange'] != null) {
      testValueRange = <TestValueRange>[];
      json['testValueRange'].forEach((v) {
        testValueRange!.add(TestValueRange.fromJson(v));
      });
    }

    if (json["helpValues"] != null) {
      testHelpValue = <TestHelpValue>[];
      json["helpValues"].forEach((v) {
        testHelpValue!.add(TestHelpValue.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['createdAt'] = createdAt;
    data['crmTestId'] = crmTestId;
    data['groupId'] = groupId;
    data['manualTest'] = manualTest;
    data['masterTestId'] = masterTestId;
    data['resultType'] = resultType;
    data['shortName'] = shortName;
    data['testFor'] = testFor;
    data['testName'] = testName;
    data['testOrProfile'] = testOrProfile;
    data['testSampleId'] = testSampleId;
    data['unit'] = unit;
    data['technique'] = technique;
    data['masterTestDepartmentId'] = masterTestDepartmentId;
    data['resultFormula'] = resultFormula;
    data['blankAuthorize'] = blankAuthorize;
    data['dependentTest'] = dependentTest;
    data['dependentOnTestId'] = dependentOnTestId;
    data['description'] = description;
    data['oem'] = oem;
    data['resultBoxType'] = resultBoxType;
    if (testValueRange != null) {
      data['testValueRange'] = testValueRange!.map((v) => v.toJson()).toList();
    }
    if (testHelpValue != null) {
      data["helpValues"] = testHelpValue!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  @override
  String toString() {
    return '$testName, $crmTestId, $shortName';
  }
}
