import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/models/igra_models/igra_bulk_test_authentication_model.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/system_test.dart';
import 'package:lis_desktop_app/models/test_help_value.dart';
import 'package:lis_desktop_app/models/test_value_range.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/system_test_store.dart';

class ResultsUtility {
  static String fixNullString(String? input, {String def = "---"}) {
    if (input == null || input.isEmpty) {
      return def;
    }

    return input;
  }

  static TestAndResult validateTestValueRange(
      TestAndResult tar, Patient patient) {
    var masterTest = MasterTestStore().findByCrmTestId(tar.test!.testId!);

    tar.result!.resultType ??= masterTest.resultType!;

    var resultType = tar.result!.resultType!;

    resultType = resultType.toLowerCase();

    if (resultType.contains("text") &&
        tar.result!.resultValue != null &&
        tar.result!.resultValue!.isNotEmpty &&
        masterTest.crmTestId != "-1") {
      List<TestHelpValue> helpValuesList = masterTest.testHelpValue!;

      var selectedValue = helpValuesList.firstWhere(
          (element) =>
              element.helpValue!.toLowerCase() ==
              tar.result!.resultValue!.toLowerCase(),
          orElse: () => TestHelpValue(helpValue: tar.result!.resultValue));

      selectedValue.isAbnormal ??= false;
      tar.result!.displayReading = selectedValue.helpValue;
      if (selectedValue.isAbnormal!) {
        tar.result!.color = LisColor.abnormalHigh;
        tar.result!.resultStatus = "Abnormal";
        tar.result!.isAbnormal = true;
        tar.result!.resultFlag = 1;
      } else {
        tar.result!.color = LisColor.backgroundColorDark;
        tar.result!.resultStatus = "Normal";
        tar.result!.isAbnormal = false;
        tar.result!.resultFlag = 0;
      }
    } else if (resultType.contains("num") &&
        tar.result!.resultValue != null &&
        tar.result!.resultValue!.isNotEmpty &&
        masterTest.crmTestId != "-1") {
      if (tar.result!.resultFlag != null) {
        tar.result!.color =
            LisColor.getColorForResultFlag(tar.result!.resultFlag!);
      }

      TestValueRange? testValueRange;
      var ageIndays = int.parse(fixNullString(patient.age)) * 365;
      TestForAnalyser? analyserTest;

      //this method is commentd for referance renge overlap testin only will uncomment once testing done

      // List<TestForAnalyser> analyserTestList = TestForAnalyserStore()
      //     .findByMachineTestIdAndMachineId(
      //         fixNullString(tar.result!.analyserTestCode),
      //         fixNullString(tar.result!.analyserId));

      List<TestForAnalyser> analyserTestList = TestForAnalyserStore()
          .findByCrmTestIdAndMachineIdandMachineTestId(
              fixNullString(tar.result!.crmTestCode),
              fixNullString(tar.result!.analyserTestCode),
              fixNullString(tar.result!.analyserId));

      if (analyserTestList.isNotEmpty) {
        analyserTest = analyserTestList[0];
      }

      if (analyserTest != null && analyserTest.testNormalValue != null) {
        if (analyserTest.testNormalValue!.isNotEmpty) {
          for (TestValueRange tv in analyserTest.testNormalValue!) {
            if (tv.ageFromInDays! <= ageIndays &&
                tv.ageToInDays! >= ageIndays) {
              testValueRange = tv;
              break;
            }
          }
        }
      } else if (masterTest.crmTestId != "-1") {
        if (masterTest.testValueRange!.isNotEmpty) {
          for (TestValueRange tv in masterTest.testValueRange!) {
            if (tv.ageFromInDays! <= ageIndays &&
                tv.ageToInDays! >= ageIndays) {
              testValueRange = tv;
              break;
            }
          }
        }
      }

      if (testValueRange == null && masterTest.testValueRange!.isNotEmpty) {
        for (TestValueRange tv in masterTest.testValueRange!) {
          if (tv.ageFromInDays! <= ageIndays && tv.ageToInDays! >= ageIndays) {
            testValueRange = tv;
            break;
          }
        }
      }

      var resVal = double.tryParse(tar.result!.resultValue.toString());

      if (testValueRange != null) {
        tar.result!.resultStatus = "Normal";
        tar.result!.isAbnormal = false;
        tar.result!.resultFlag = 0;
        if (tar.result!.resultValue == "Below reportable range") {
          tar.result!.resultFlag = -1;
        } else if (tar.result!.resultValue == "More than reportable range") {
          tar.result!.resultFlag = 1;
        }
//================================================
        if (patient.gender!.toLowerCase().startsWith("m")) {
          tar.result!.displayReading = testValueRange.displayRegardingMale;
          tar.result!.resultRangeFrom = testValueRange.maleNormalFrom;
          tar.result!.resultRangeTo = testValueRange.maleNormalTo;
          if (testValueRange.maleCriticalMin != null &&
              (testValueRange.maleCriticalMax != 0 &&
                  testValueRange.maleCriticalMin != 0) &&
              resVal != null &&
              resVal <= testValueRange.maleCriticalMin!) {
            tar.result!.resultFlag = -2;
            tar.result!.resultStatus = "Critical Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.maleNormalFrom != null &&
              testValueRange.maleNormalFrom != -1 &&
              resVal != null &&
              resVal < testValueRange.maleNormalFrom!) {
            tar.result!.resultFlag = -1;
            tar.result!.resultStatus = "Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.maleCriticalMax != null &&
              (testValueRange.maleCriticalMax != 0 &&
                  testValueRange.maleCriticalMin != 0) &&
              resVal != null &&
              resVal >= testValueRange.maleCriticalMax!) {
            tar.result!.resultFlag = 2;
            tar.result!.resultStatus = "Critical High";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.maleNormalTo != null &&
              testValueRange.maleNormalTo != -1 &&
              resVal != null &&
              resVal > testValueRange.maleNormalTo!) {
            tar.result!.resultFlag = 1;
            tar.result!.resultStatus = "High";
            tar.result!.isAbnormal = true;
          }
        } else {
          tar.result!.displayReading = testValueRange.displayRegardingFemale;
          tar.result!.resultRangeFrom = testValueRange.femaleNormalFrom;
          tar.result!.resultRangeTo = testValueRange.femaleNormalTo;
          if (testValueRange.femaleCriticalMin != null &&
              testValueRange.femaleCriticalMin != -1 &&
              resVal != null &&
              resVal <= testValueRange.femaleCriticalMin!) {
            tar.result!.resultFlag = -2;
            tar.result!.resultStatus = "Critical Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.femaleNormalFrom != null &&
              testValueRange.femaleNormalFrom != -1 &&
              resVal != null &&
              resVal < testValueRange.femaleNormalFrom!) {
            tar.result!.resultFlag = -1;
            tar.result!.resultStatus = "Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.femaleCriticalMax != null &&
              testValueRange.femaleCriticalMax != -1 &&
              resVal != null &&
              resVal >= testValueRange.femaleCriticalMax!) {
            tar.result!.resultFlag = 2;
            tar.result!.resultStatus = "Critical High";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.femaleNormalTo != null &&
              testValueRange.femaleNormalTo != -1 &&
              resVal != null &&
              resVal > testValueRange.femaleNormalTo!) {
            tar.result!.resultFlag = 1;
            tar.result!.resultStatus = "Low";
            tar.result!.isAbnormal = true;
          }
        }

        tar.result!.color =
            LisColor.getColorForResultFlag(tar.result!.resultFlag!);
      }
    }

    return tar;
  }

  static GetBulkTests validateTestValueRangeForIgra(
      GetBulkTests tar, String gender, String age) {
    var masterTest = MasterTestStore().findByCrmTestId(tar.test!.testId!);

    tar.result!.resultType ??= masterTest.resultType!;

    var resultType = tar.result!.resultType!;

    resultType = resultType.toLowerCase();

    if (resultType.contains("text") &&
        tar.result!.resultValue != null &&
        tar.result!.resultValue!.isNotEmpty &&
        masterTest.crmTestId != "-1") {
      List<TestHelpValue> helpValuesList = masterTest.testHelpValue!;

      var selectedValue = helpValuesList.firstWhere(
          (element) =>
              element.helpValue!.toLowerCase() ==
              tar.result!.resultValue!.toLowerCase(),
          orElse: () => TestHelpValue(helpValue: tar.result!.resultValue));

      selectedValue.isAbnormal ??= false;
      tar.result!.displayReading = selectedValue.helpValue;
      if (selectedValue.isAbnormal!) {
        tar.result!.color = LisColor.abnormalHigh;
        tar.result!.resultStatus = "Abnormal";
        tar.result!.isAbnormal = true;
        tar.result!.resultFlag = 1;
      } else {
        tar.result!.color = LisColor.backgroundColorDark;
        tar.result!.resultStatus = "Normal";
        tar.result!.isAbnormal = false;
        tar.result!.resultFlag = 0;
      }
    } else if (resultType.contains("num") &&
        tar.result!.resultValue != null &&
        tar.result!.resultValue!.isNotEmpty &&
        masterTest.crmTestId != "-1") {
      if (tar.result!.resultFlag != null) {
        tar.result!.color =
            LisColor.getColorForResultFlag(tar.result!.resultFlag!);
      }

      TestValueRange? testValueRange;
      var ageIndays = int.parse(fixNullString(age)) * 365;
      TestForAnalyser? analyserTest;
      List<TestForAnalyser> analyserTestList = TestForAnalyserStore()
          .findByMachineTestIdAndMachineId(
              fixNullString(tar.result!.analyserTestCode),
              fixNullString(tar.result!.analyserId));

      if (analyserTestList.isNotEmpty) {
        analyserTest = analyserTestList[0];
      }

      if (analyserTest != null && analyserTest.testNormalValue != null) {
        if (analyserTest.testNormalValue!.isNotEmpty) {
          for (TestValueRange tv in analyserTest.testNormalValue!) {
            if (tv.ageFromInDays! <= ageIndays &&
                tv.ageToInDays! >= ageIndays) {
              testValueRange = tv;
              break;
            }
          }
        }
      } else if (masterTest.crmTestId != "-1") {
        if (masterTest.testValueRange!.isNotEmpty) {
          for (TestValueRange tv in masterTest.testValueRange!) {
            if (tv.ageFromInDays! <= ageIndays &&
                tv.ageToInDays! >= ageIndays) {
              testValueRange = tv;
              break;
            }
          }
        }
      }

      if (testValueRange == null && masterTest.testValueRange!.isNotEmpty) {
        for (TestValueRange tv in masterTest.testValueRange!) {
          if (tv.ageFromInDays! <= ageIndays && tv.ageToInDays! >= ageIndays) {
            testValueRange = tv;
            break;
          }
        }
      }

      var resVal = double.tryParse(tar.result!.resultValue.toString());

      if (testValueRange != null) {
        tar.result!.resultStatus = "Normal";
        tar.result!.isAbnormal = false;
        tar.result!.resultFlag = 0;
        if (tar.result!.resultValue == "Below reportable range") {
          tar.result!.resultFlag = -1;
        } else if (tar.result!.resultValue == "More than reportable range") {
          tar.result!.resultFlag = 1;
        }

        if (gender.toLowerCase().startsWith("m")) {
          tar.result!.displayReading = testValueRange.displayRegardingMale;
          tar.result!.resultRangeFrom = testValueRange.maleNormalFrom;
          tar.result!.resultRangeTo = testValueRange.maleNormalTo;
          if (testValueRange.maleCriticalMin != null &&
              (testValueRange.maleCriticalMax != 0 &&
                  testValueRange.maleCriticalMin != 0) &&
              resVal != null &&
              resVal <= testValueRange.maleCriticalMin!) {
            tar.result!.resultFlag = -2;
            tar.result!.resultStatus = "Critical Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.maleNormalFrom != null &&
              testValueRange.maleNormalFrom != -1 &&
              resVal != null &&
              resVal < testValueRange.maleNormalFrom!) {
            tar.result!.resultFlag = -1;
            tar.result!.resultStatus = "Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.maleCriticalMax != null &&
              (testValueRange.maleCriticalMax != 0 &&
                  testValueRange.maleCriticalMin != 0) &&
              resVal != null &&
              resVal >= testValueRange.maleCriticalMax!) {
            tar.result!.resultFlag = 2;
            tar.result!.resultStatus = "Critical High";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.maleNormalTo != null &&
              testValueRange.maleNormalTo != -1 &&
              resVal != null &&
              resVal > testValueRange.maleNormalTo!) {
            tar.result!.resultFlag = 1;
            tar.result!.resultStatus = "High";
            tar.result!.isAbnormal = true;
          }
          // else if (testValueRange.maleNormalTo == null ||
          //     testValueRange.maleCriticalMax == null ||
          //     testValueRange.maleCriticalMin == null) {
          //   tar.result!.resultFlag = 0;
          //   tar.result!.resultStatus = "Normal";
          //   tar.result!.isAbnormal = false;
          // }
        } else {
          tar.result!.displayReading = testValueRange.displayRegardingFemale;
          tar.result!.resultRangeFrom = testValueRange.femaleNormalFrom;
          tar.result!.resultRangeTo = testValueRange.femaleNormalTo;
          if (testValueRange.femaleCriticalMin != null &&
              testValueRange.femaleCriticalMin != -1 &&
              resVal != null &&
              resVal <= testValueRange.femaleCriticalMin!) {
            tar.result!.resultFlag = -2;
            tar.result!.resultStatus = "Critical Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.femaleNormalFrom != null &&
              testValueRange.femaleNormalFrom != -1 &&
              resVal != null &&
              resVal < testValueRange.femaleNormalFrom!) {
            tar.result!.resultFlag = -1;
            tar.result!.resultStatus = "Low";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.femaleCriticalMax != null &&
              testValueRange.femaleCriticalMax != -1 &&
              resVal != null &&
              resVal >= testValueRange.femaleCriticalMax!) {
            tar.result!.resultFlag = 2;
            tar.result!.resultStatus = "Critical High";
            tar.result!.isAbnormal = true;
          } else if (testValueRange.femaleNormalTo != null &&
              testValueRange.femaleNormalTo != -1 &&
              resVal != null &&
              resVal > testValueRange.femaleNormalTo!) {
            tar.result!.resultFlag = 1;
            tar.result!.resultStatus = "Low";
            tar.result!.isAbnormal = true;
          }
          // else if (testValueRange.femaleNormalTo == null ||
          //     testValueRange.femaleCriticalMax == null ||
          //     testValueRange.femaleCriticalMin == null) {
          //   tar.result!.resultFlag = 0;
          //   tar.result!.resultStatus = "Normal";
          //   tar.result!.isAbnormal = false;
          // }
        }

        tar.result!.color =
            LisColor.getColorForResultFlag(tar.result!.resultFlag!);
      }
    }

    return tar;
  }
}
