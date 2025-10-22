import 'package:lis_desktop_app/models/patient_test.dart';
import 'package:lis_desktop_app/models/test_result.dart';

class BookingDetailsResponse {
  String? message;
  int? statusCode;
  List<TestAndResult>? testAndResultList;

  BookingDetailsResponse.fromJson(Map<String, dynamic> json) {
    if (json["testAndResultList"] != null) {
      testAndResultList = [];
      json["testAndResultList"].forEach((v) {
        testAndResultList!.add(TestAndResult.fromJson(v));
      });
    }
  }
}

class TestAndResult {
  TestResult? result;
  PatientTest? test;
  String? bookingImageUrl;
  String? resultBoxType;
  bool? isCytoHistoFilled;
  int? histoCytoMinSlidesRequired;
  int? cultureStatus;
  Map<int, String>? cultureStaticValue; // ✅ int keys, string values

//   Histo small: 2 slides
// Histo medium: 7 slides
// Histo large 15 slides
// FNAC: 8 slides
// PAP Smear: 1 slide
// Body fluid: 2 slide

  TestAndResult() {
    result = null;
    test = null;
  }

  TestAndResult.fromJson(Map<String, dynamic> json) {
    if (json["test"] != null) {
      test = PatientTest.fromJson(json["test"]);
    }

    bookingImageUrl = json['bookingImageUrl'];
    resultBoxType = json['resultBoxType'];
    isCytoHistoFilled = json['isCytoHistoFilled'];
    histoCytoMinSlidesRequired = json['histoCytoMinSlidesRequired'];
    cultureStatus = json['cultureStatus'];

    // ✅ handle cultureStaticValue with int keys
    if (json['cultureStaticValue'] != null) {
      cultureStaticValue = (json['cultureStaticValue'] as Map<String, dynamic>)
          .map((key, value) => MapEntry(int.parse(key), value.toString()));
    }

    if (json["result"] != null) {
      result = TestResult.fromJson(json["result"]);
    }
  }

  toJson() {
    Map<String, dynamic> json = <String, dynamic>{};
    json["test"] = test!.toJson();
    json["result"] = result!.toJson();
    json['bookingImageUrl'] = bookingImageUrl;
    json['resultBoxType'] = resultBoxType;
    json['isCytoHistoFilled'] = isCytoHistoFilled;
    json['histoCytoMinSlidesRequired'] = histoCytoMinSlidesRequired;
    json['cultureStatus'] = cultureStatus;
    if (cultureStaticValue != null) {
      json['cultureStaticValue'] = cultureStaticValue!
          .map((key, value) => MapEntry(key.toString(), value));
    }
    return json;
  }
}
