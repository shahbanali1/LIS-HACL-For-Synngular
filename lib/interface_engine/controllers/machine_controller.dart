import 'dart:convert';

import 'package:lis_desktop_app/interface_engine/controller_base.dart';
import 'package:lis_desktop_app/interface_engine/reponse/barcode_response.dart';
import 'package:lis_desktop_app/interface_engine/reponse/http_base_response.dart';
import 'package:lis_desktop_app/interface_engine/reponse/machine_list_reponse.dart';
import 'package:lis_desktop_app/interface_engine/requests/bar_code_detail_request.dart';
import 'package:lis_desktop_app/interface_engine/requests/barcode_result_request.dart';
import 'package:lis_desktop_app/interface_engine/requests/machine_status_update_request.dart';
import 'package:lis_desktop_app/models/barcode_details_response.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/patient_test.dart';
import 'package:lis_desktop_app/models/save_test_result_request.dart';
import 'package:lis_desktop_app/models/sync_machine_response.dart';
import 'package:lis_desktop_app/models/system_test.dart';
import 'package:lis_desktop_app/models/test_result.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/lab_machine_storage.dart';
import 'package:lis_desktop_app/storage/log_store.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/system_test_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:shelf_plus/shelf_plus.dart';
import 'package:uuid/uuid.dart';

class MachineController extends InterfaceController {
  Future<Response> handleMachineListGet(Request request) async {
    var response = MachineListResponse();
    //response.machines = AnalyserStore.instance.getAllAnalysers();
    AnalyserListResponse res = await APIManager().getAllAnalysersForCenter();
    response.machines = res.machineDataList!;
    response.code = 1;
    response.message = "Success";
    return Response.ok(jsonEncode(response));
  }

  Future<Response> handleMachineStatusUpdatePost(Request request) async {
    var response = HttpBaseResponse();
    MachineStatusUpdateRequest body =
        MachineStatusUpdateRequest.fromJson(await request.body.asJson);
    MemCache().setMachineStatus(body);
    response.code = 1;
    response.message = "ok";
    return Response.ok(jsonEncode(response));
  }

  Future<Response> handleBarcodeDetailRequestPost(Request request) async {
    var response = InterfaceBarcodeDetailResponse();
    BarcodeDetailRequest body =
        BarcodeDetailRequest.fromJson(await request.body.asJson);

    BarcodeDetailsResponse barcodeDetailResponse =
        await APIManager().getBarcodeTests(body.barcode!);

    if (barcodeDetailResponse.statusCode == 1) {
      Patient patient = barcodeDetailResponse.patient!;
      var analyserTests =
          TestForAnalyserStore().findByMachineId(body.machineId!);
      var analyser = AnalyserStore.instance.findByMachineId(body.machineId);
      List<String> machineTests = [];

      for (TestAndResult tar in barcodeDetailResponse.bookingTestAndResult!) {
        PatientTest pt = tar.test!;

        if (pt.barCodeId != body.barcode) {
          continue;
        }

        print("TEST ID ${pt.testId!}");
        var test = analyserTests.firstWhere(
            (element) => element.crmTestId == pt.testId,
            orElse: () => TestForAnalyser(crmTestId: "-1"));

        if (test.crmTestId != "-1") {
          var testResult = tar.result;

          if (testResult == null) {
            testResult = TestResult(pt.testId,
                resultId: const Uuid().v4(),
                testBookingId: patient.bookingId,
                testInfoId: pt.lisTestInformationId,
                barCode: pt.barCodeId,
                department: pt.lisMasterTestDepartmentId,
                testName: pt.testName);
          } else if (testResult.resultValue != null &&
              testResult.resultValue!.isNotEmpty) {
            continue;
          }

          testResult.resultUnit = test.unit;
          testResult.technique = test.technique;
          testResult.analyserId = analyser.machineId;
          testResult.analyserTestCode = test.machineTestName;
          testResult.analyserName = analyser.machineName;
          testResult.approvedByDoctor = false;
          testResult.resultFlag = 1;

          machineTests.add(test.machineTestId!);

          final SaveTestResultRequest request = Commonfunctions.instance
              .getSaveTestResultRequest(patient.bookingId!, testResult, "");
          APIManager().saveTestResult(request).then((value) {
            if (value.statusCode != 1) {
              LogStore()
                  .addLog(value.toString(), "SAVE RESULT ERROR", type: "E");
            } else {
              LogStore().addLog(value.toString(), "SAVED RESULT", type: "I");
            }
          }).catchError((error) {
            LogStore().addLog(error.toString(), "SAVE RESULT ERROR", type: "E");
          }).onError(
            (error, stackTrace) {
              LogStore()
                  .addLog(error.toString(), "SAVE RESULT ERROR", type: "E");
            },
          );
        }
      }

      response.firstName = patient.firstName;
      response.lastName = patient.lastName;
      response.testCodes = machineTests;
      response.sampleTye = "Serum";
      response.actionCode = "A";
      response.gender = patient.getGenderChar();
      response.code = 1;
      response.message = "ok";
    } else {
      response.firstName = "NA";
      response.lastName = "NA";
      response.testCodes = [];
      response.sampleTye = "Serum";
      response.actionCode = "C";
      response.gender = "U";
      response.code = 1;
      response.message = "ok";
    }

    response.barcode = body.barcode;

    return Response.ok(jsonEncode(response));
  }

  Future<Response> handleBarcodeResultUpdatePost(Request request) async {
    var response = HttpBaseResponse();
    BarcodeResultRequest body =
        BarcodeResultRequest.fromJson(await request.body.asJson);
    body.testCode = body.testCode!.replaceAll(RegExp(r"\^"), "");
    body.testCode = body.testCode!.replaceAll(RegExp(r"\x"), "");
    LogStore().addLog("Result: ${body.toJson()}", "MACHINE RESULT");
    APIManager().addResultLog(body);

    BarcodeDetailsResponse barcodeDetailResponse =
        await APIManager().getBarcodeTests(body.barcode!);

    if (barcodeDetailResponse.statusCode == 1) {
      var patient = barcodeDetailResponse.patient!;

      body.testCode = body.testCode!.replaceAll(RegExp(r"\^"), "");

      for (TestAndResult tar in barcodeDetailResponse.bookingTestAndResult!) {
        PatientTest pt = tar.test!;

        if (pt.barCodeId != body.barcode) {
          continue;
        }
        var analyser = AnalyserStore.instance.findByMachineId(body.machineId);
        var analyserTests = TestForAnalyserStore()
            .findByMachineTestIdAndMachineId(body.testCode!, body.machineId!);
        var analyserTest = analyserTests.first;

        for (TestForAnalyser tfa in analyserTests) {
          if (pt.testId == tfa.crmTestId) {
            analyserTest = tfa;
            break;
          }
        }

        if (pt.testId != analyserTest.crmTestId) {
          continue;
        }

        var testResult = tar.result;

        testResult ??= TestResult(pt.testId,
            testBookingId: patient.bookingId,
            testInfoId: pt.lisTestInformationId,
            barCode: pt.barCodeId,
            department: pt.lisMasterTestDepartmentId,
            testName: pt.testName,
            resultId: const Uuid().v4());

        testResult.analyserName = analyser.machineName;
        testResult.analyserTestCode = analyserTest.machineTestName;
        testResult.analyserId = analyser.machineId;
        testResult.approvedByDoctor = false;
        testResult.resultFlag = 2;

        if (analyser.machineId != "-1") {
          testResult.analyserName = analyser.machineName;
        }

        testResult.resultUnit = analyserTest.unit;
        testResult.technique = analyserTest.technique;
        testResult.analyserId = analyser.machineId;
        testResult.analyserTestCode = analyserTest.machineTestName;

        testResult.resultValue = roundNumericValue(body.resultVaue!);
        testResult.analyserValue = roundNumericValue(body.resultVaue!);
        // testResult.resultValue = body.resultVaue!;
        // testResult.analyserValue = body.resultVaue!;
        testResult.approvedByDoctor = false;
        testResult.resultDateTime = body.testFinishedAt;
        testResult.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
        testResult.setSavedOnCrm(true);
        tar.result = testResult;

        tar = ResultsUtility.validateTestValueRange(tar, patient);

        final SaveTestResultRequest request = Commonfunctions.instance
            .getSaveTestResultRequest(patient.bookingId!, tar.result!, "");

        APIManager().saveTestResult(request).then((value) {
          if (value.statusCode != 1) {
            LogStore().addLog(value.toString(), "SAVE RESULT ERROR", type: "E");
          } else {
            LogStore().addLog(value.toString(), "SAVED RESULT", type: "I");
          }
        }).catchError((error) {
          LogStore().addLog(error.toString(), "SAVE RESULT ERROR", type: "E");
        }).onError(
          (error, stackTrace) {
            LogStore().addLog(error.toString(), "SAVE RESULT ERROR", type: "E");
          },
        );

        break;
      }
    }

    response.code = 1;
    response.message = "ok";
    return Response.ok(jsonEncode(response));
  }

  String roundNumericValue(String input) {
    if (double.tryParse(input) != null) {
      double numericValue = double.parse(input);
      String roundedValue = numericValue.toStringAsFixed(2);
      return roundedValue;
    }
    return input;
  }
}
