import 'package:lis_desktop_app/models/test_comments.dart';
import 'package:lis_desktop_app/models/test_interpretation.dart';
import 'package:lis_desktop_app/models/test_sample.dart';
import 'package:lis_desktop_app/models/test_value_range.dart';

class TestForAnalyser {
  String? lisLabTestId;
  String? crmTestId;
  String? machineId;
  String? machineTestId;
  String? machineTestName;
  String? systemRegistrationId;
  String? technique;
  String? testName;
  List<TestValueRange>? testNormalValue;
  String? unit;
  TestInterpretation? interpretation;
  List<TestComments>? testComments;
  TestSample? testSample;
  List<String>? lisTestNormaValueId;

  TestForAnalyser(
      {this.lisLabTestId,
      this.crmTestId,
      this.machineId,
      this.machineTestId,
      this.machineTestName,
      this.systemRegistrationId,
      this.technique,
      this.testName,
      this.testNormalValue,
      this.unit});

  TestForAnalyser.fromJson(Map<String, dynamic> json) {
    lisLabTestId = json['lisLabTestId'];
    crmTestId = json['crmTestId'];
    machineId = json['machineId'];
    machineTestId = json['machineTestId'];
    machineTestName = json['machineTestName'];
    systemRegistrationId = json['systemRegistrationId'];
    technique = json['technique'];
    testName = json['testName'];
    if (json['testNormalValue'] != null) {
      testNormalValue = <TestValueRange>[];
      json['testNormalValue'].forEach((v) {
        testNormalValue!.add(TestValueRange.fromJson(v));
      });
    }
    unit = json['unit'];
    interpretation = json['interpretation'] != null
        ? TestInterpretation.fromJson(json['interpretation'])
        : null;
    if (json['testComments'] != null) {
      testComments = <TestComments>[];
      json['testComments'].forEach((v) {
        testComments!.add(TestComments.fromJson(v));
      });
    }
    testSample = json['testSample'] != null
        ? TestSample.fromJson(json['testSample'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['lisLabTestId'] = lisLabTestId;
    data['crmTestId'] = crmTestId;
    data['machineId'] = machineId;
    data['machineTestId'] = machineTestId;
    data['machineTestName'] = machineTestName;
    data['systemRegistrationId'] = systemRegistrationId;
    data['technique'] = technique;
    data['testName'] = testName;
    if (testNormalValue != null) {
      data['testNormalValue'] =
          testNormalValue!.map((v) => v.toJson()).toList();
    }
    data['unit'] = unit;
    return data;
  }

  @override
  String toString() {
    return "$machineTestName $testName $crmTestId $machineTestId";
  }
}
