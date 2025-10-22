import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/interface_engine/requests/barcode_result_request.dart';
import 'package:lis_desktop_app/models/add_machine_response.dart';
import 'package:lis_desktop_app/models/barcode_details_response.dart';
import 'package:lis_desktop_app/models/base_response_model.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/models/booking_test_result_model.dart';
import 'package:lis_desktop_app/models/center_name_model.dart';
import 'package:lis_desktop_app/models/cyto_histo_model.dart';
import 'package:lis_desktop_app/models/dashboard_count_response.dart';
import 'package:lis_desktop_app/models/dashboard_patient_list_response.dart';
import 'package:lis_desktop_app/models/dashboard_response.dart';
import 'package:lis_desktop_app/models/dashboard_test_list_response.dart';
import 'package:lis_desktop_app/models/download_document_response.dart';
import 'package:lis_desktop_app/models/filter_patient_by_booking_response.dart';
import 'package:lis_desktop_app/models/histo_cyto_audit_model.dart';
import 'package:lis_desktop_app/models/igra_models/igra_bulk_test_authentication_model.dart';
import 'package:lis_desktop_app/models/important_remark_model.dart';
import 'package:lis_desktop_app/models/internal_remark_audit_model.dart';
import 'package:lis_desktop_app/models/inventory_models/item_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/material_add_model.dart';
import 'package:lis_desktop_app/models/inventory_models/material_issue_model.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_in_hand_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_in_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/stock_out_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/vendor_list_model.dart';
import 'package:lis_desktop_app/models/inventory_models/warehouse_list_model.dart';
import 'package:lis_desktop_app/models/lab_technician_models/lab_technician_department_model.dart';
import 'package:lis_desktop_app/models/lab_technician_models/lab_technician_users_model.dart';
import 'package:lis_desktop_app/models/lab_technician_models/lab_technician_model.dart';
import 'package:lis_desktop_app/models/lab_technician_models/lt_user_details_model.dart';
import 'package:lis_desktop_app/models/master_comment_model.dart';
import 'package:lis_desktop_app/models/master_department_model.dart';
import 'package:lis_desktop_app/models/master_interpretation.dart';
import 'package:lis_desktop_app/models/master_interpretation_model.dart';
import 'package:lis_desktop_app/models/master_profile.dart';
import 'package:lis_desktop_app/models/master_profile_model.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/patient_history_result_model.dart';
import 'package:lis_desktop_app/models/profile_report_model.dart';
import 'package:lis_desktop_app/models/quality_control_model.dart';
import 'package:lis_desktop_app/models/reject_models/rejected_sample_model.dart';
import 'package:lis_desktop_app/models/reports/histo_cyto_summary_model.dart';
import 'package:lis_desktop_app/models/response_wrapper_system_test.dart';
import 'package:lis_desktop_app/models/result_audit_model.dart';
import 'package:lis_desktop_app/models/save_test_result_request.dart';
import 'package:lis_desktop_app/models/save_test_result_response.dart';
import 'package:lis_desktop_app/models/system_test.dart';
import 'package:lis_desktop_app/models/add_machine_test_response.dart';
import 'package:lis_desktop_app/models/equipment_model.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/models/otp_verify_model.dart';
import 'package:lis_desktop_app/models/login_model.dart';
import 'package:http/http.dart' as http;
import 'package:lis_desktop_app/models/sync_machine_response.dart';
import 'package:lis_desktop_app/models/system_registration_response.dart';
import 'package:lis_desktop_app/models/system_registration_status_response.dart';
import 'package:lis_desktop_app/models/test_booking_response.dart';
import 'package:lis_desktop_app/models/sample_test_model.dart';
import 'package:lis_desktop_app/models/test_name_model.dart';
import 'package:lis_desktop_app/models/test_wise_report_model.dart';
import 'package:lis_desktop_app/models/update_booking_sync_status.dart';
import 'package:lis_desktop_app/models/upload_csv_file_model.dart';
import 'package:lis_desktop_app/models/verify_token_response.dart';
import 'package:lis_desktop_app/models/version_update_model.dart';
import 'package:lis_desktop_app/models/worklist_model.dart';
import 'package:lis_desktop_app/storage/log_store.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class APIManager {
  static final APIManager _singleton = APIManager._internal();
  final SharedPreferenceData _sharedPreferenceData = SharedPreferenceData();

  factory APIManager() {
    return _singleton;
  }

  APIManager._internal();

  //Development Environment
  static const baseServer = ".lis.";

  static var baseUrl = "http://localhost:8080";

  static const baseUrlDashboard = "http://localhost:8080";

  String get loginApiUrl => "$baseUrl/loginUser";
  String get otpVerifyApiUrl => "$baseUrl/verifyOtp";
  String get machinesFromApi => "$baseUrl/geAllEquipmentName";
  String get registerSystemApiUrl =>
      "$baseUrl/systemRegistration"; //API Not using
  String get registerSystemStatusApiUrl =>
      "$baseUrl/getSystemDetails"; //API Not using
  String get addMachineApiUrl => "$baseUrl/addMachine";
  String get syncMachineApiUrl => "$baseUrl/getAllMachine";
  String get editMachineAPIUrl => "$baseUrl/updateMachine";
  String get deleteMachineAPI => "$baseUrl/removeMachine";
  String get getSystemTestsUrl => "$baseUrl/getSystemTest";
  String get getTestBookingsUrl => "$baseUrl/getAllBookingTest";
  String get getTestBookingsUrlNew => "$baseUrl/booking/getBooking";
  String get getTestBookingDetailssUrl => "$baseUrl/booking/getTestAndResult";
  String get syncBookingUpdateStatusUrl => "$baseUrl/lisSentBookingStatus";
  String get getMasterTestListApi => "$baseUrl/getAllMasterTest";
  String get addMachineTestApi => "$baseUrl/addMachineTest";
  String get removeMachineTestApi => "$baseUrl/removeMachineTest";
  String get saveTestResultApi => "$baseUrl/testResult/saveTestResult";
  String get authorizeTestResultApi =>
      "$baseUrl/testResult/authorizeTestResult";
  String get updateMasterTestAPI => "$baseUrl/updateMasterTest";
  String get addMasterTestAPI => "$baseUrl/addMasterTest";
  String get validateTokenApi => "$baseUrl/verifyToken";
  String get getMasterTestCommentAPI =>
      "$baseUrl/masterComment/getMasterComment";
  String get addMasterTestCommentAPI =>
      "$baseUrl/masterComment/addMasterComment";
  String get updateMasterCommentAPI =>
      "$baseUrl/masterComment/updateMasterComment";
  String get removeMasterCommentAPI =>
      "$baseUrl/masterComment/removeMasterComment";
  String get getAllMasterCommentAPI =>
      "$baseUrl/masterComment/getAllMasterComment";
  String get getAllMasterInterpretationAPI =>
      "$baseUrl/interpretation/getAllInterpretation";
  String get addMasterInterpretationAPI =>
      "$baseUrl/interpretation/aadInterpretation";
  String get removeMasterInterpretationAPI =>
      "$baseUrl/interpretation/removeInterpretation";
  String get updateMasterInterpretationAPI =>
      "$baseUrl/interpretation/updateInterpretation";
  String get removeTestRangeAPI => "$baseUrl/removeTestRange";
  String get getBookingTestResultAPI =>
      "$baseUrl/testResult/getBookingTestResult";
  String get getMasterProfileAPI =>
      "$baseUrl/masterProfile/getAllMasterProfile";
  String get addMasterProfileAPI => "$baseUrl/masterProfile/addMasterProfile";
  String get removeMasterProfileAPI =>
      "$baseUrl/masterProfile/removeMasterProfile";
  String get getAllTestSampleAPI => "$baseUrl/getAllTestSample";
  String get getAllDeparmentsAPI => "$baseUrl/getAllMasterTestDepartment";
  String get addPatientAndTestResultAPI => "$baseUrl/addPatientAndTestResult";
  String get dashboardResultAPI => "$baseUrl/dashboard/getTestStatus";
  String get documentAttachmentAPI => "$baseUrl/testResult/documentAttachment";
  String get downloadAttachmentAPI =>
      "$baseUrl/testResult/getDocumentAttachment";
  String get removeDocumentAPI =>
      "$baseUrl/testResult/removeDocumentAttachment";
  String get filterPatientByBookingAPI => "$baseUrl/getBookingTest";
  String get addImportantRemarkAPI => "$baseUrl/addImportantRemark";
  String get getImportantRemarkAPI => "$baseUrl/getImportantRemark";
  String get removeImportantRemarkAPI => "$baseUrl/removeImportantRemark";
  String get getBookingDocumentsAPI => "$baseUrl/getBookingDocumentAttachment";
  String get getStockInHandListAPI => "$baseUrl/stock/getAllStock";
  String get getWarehouseListAPI => "$baseUrl/stock/getWarehouse";
  String get materialInAPI => "$baseUrl/material/materialIn";
  String get getVendorListAPI => "$baseUrl/vendor/getAllVendor";
  String get getIteListAPI => "$baseUrl/item/getItem";
  String get getStockInListAPI => "$baseUrl/material/getMaterialIn";
  String get issueMaterialAPI => "$baseUrl/material/materialOut";
  String get getStockOutListAPI => "$baseUrl/material/getMaterialOut";
  String get getBarcodeDetailsAPI => "$baseUrl/booking/getTestByBarcode";
  String get logResultAPI => "$baseUrl/log/addResultLog";
  //WorkList
  String get getWorkListAPI => "$baseUrlDashboard/dashboard/getDashboardStatus";
  //get QC list
  String get getQualityControlList => "$baseUrl/getQcForMachine";
  //Add QC
  String get addQualityControl => "$baseUrl/addQc";
  //Search by barcode
  String get barcodeSearchAPI => "$baseUrl/booking/getTestByBarcode";
  //worksheer search by barcode
  String get worklistSearchByBarcode =>
      "$baseUrl/dashboard/getPatientDetailsByBarcode";
  String get getPatientDetailsByBarcodeAndTest =>
      "$baseUrlDashboard/dashboard/getPatientDetailsByBarcodeAndTest";
  //worksheet center by filter
  String get getBookingCenterNameList =>
      "$baseUrlDashboard/dashboard/getBookingCenterName";

  //Profile Report tab API
  String get getProfileReport => "$baseUrl/dashboard/getProfileReport";

  //Test count api
  String get getTestCountReportAPI =>
      "$baseUrlDashboard/report/getTestReportData";

  //Summary report
  String get getSummaryReport => "$baseUrlDashboard/report/getSummaryReport";

  //Test Wise Report
  String get getTestNameList => "$baseUrlDashboard/report/getReportTestName";

  //TestReportListData
  String get getTestReportListData => "$baseUrlDashboard/report/getReportData";

  String get getTestCountForKeyApi =>
      "$baseUrlDashboard/dashboard/getDashboardCounts";

  String get getDashboardTestsList =>
      "$baseUrlDashboard/dashboard/getDashBoardTestDetailsCount";

  String get getDashboardPatientsList =>
      "$baseUrlDashboard/dashboard/getDashboardPatient";
  //Result audit report api
  String get getResultAuditReport => "$baseUrlDashboard/report/getAudit";

  String get getProvisionalWorksheetList =>
      "$baseUrlDashboard/dashboard/getProvisionalPatient";

  String get getFinalWorksheetList =>
      "$baseUrlDashboard/dashboard/getFinalPatient";

  String get getPatientHistoryList =>
      "$baseUrlDashboard/dashboard/getTotalHistoryPatient";

  String get getPatientHistoryResultList =>
      "$baseUrlDashboard/dashboard/getResultTestDetails";

  String get getRejectedSampleList =>
      "$baseUrlDashboard/rejectSample/getRejectSampleDetails";

  String get getPatientCountDetails =>
      "$baseUrlDashboard/dashboard/getPatientDetailsDashboard";

  String get bulkAuthonticationAPI =>
      "$baseUrlDashboard/getBulkAuthorizationData";

  String get uploadCSVFileAPI => "$baseUrlDashboard/readExcelResultData";

  String get bulkAuthenticationListApi => "$baseUrlDashboard/getBulkTestData";

  String get getLabTechnicianUserListApi => "$baseUrlDashboard/getAllUser";

  String get removeLabTechnicianApi => "$baseUrlDashboard/removeUser";

  String get getLabTechnicianDeoartmentsApi =>
      "$baseUrlDashboard/getDepartment";

  String get addLabTechnicianApi => "$baseUrlDashboard/addUser";

  String get updateLabTechnicianApi => "$baseUrlDashboard/updateUser";

  String get getLabTechnicianDetailsAPI => "$baseUrlDashboard/getUserDetails";

  String get previewReportDataAPI => "$baseUrlDashboard/previewReportData";

  String get addTestInTestWiseReportAPI =>
      "$baseUrlDashboard/report/addReportTestName";

  String get saveUpdateCytoHistoDetails =>
      "$baseUrl/testResult/optionalTestResult";

  String get getCytoHistoDetails => "$baseUrl/testResult/getOptionalTestResult";

  String get getInternalRemarkAuditAPI => "$baseUrl/getAuditImportantRemark";

  String get getHistoCytoSummaryReportAPI =>
      "$baseUrlDashboard/report/getHistocytesSummary";

  String get versionUpdateAPI => "$baseUrl/lisVersion/getLisVersionDetails";
  String get histoCytoAuditReportAPI =>
      "$baseUrl/testResult/getOptionalTestResultAudit";

  String get getPatientTestReportListForAdmin =>
      "$baseUrlDashboard/getPatientTestReportAdminData";

  String get getTestName => "$baseUrlDashboard/getTestName";

  String get saveVerifyPatientDataAdmin =>
      "$baseUrlDashboard/saveVerifyPatientTestData";

  String get getPatientTestReportForDoctor =>
      "$baseUrlDashboard/getPatientTestReportDoctorData";

  String get getCriticalPatientList =>
      "$baseUrlDashboard/rejectSample/getCriticalPatientDetails";

  String extractIpAddress(String inputUrl) {
    final ipAddressRegex = RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b');
    final match = ipAddressRegex.firstMatch(inputUrl);
    if (match != null && match.group(0) != null) {
      return match.group(0)!;
    }
    return "";
  }

  void setBaseUrl(String base) {
    baseUrl = base;

    if (baseUrl.startsWith("http://") || baseUrl.startsWith("https://")) {
      print("Base is $baseUrl");
    } else {
      baseUrl = "http://$baseUrl";
      print("Base is $baseUrl");
    }
  }

  //Check interner connecction
  Future<bool> isConnected() async {
    return true;
  }

  dynamic decodeUtf8Json(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Map<String, String> requestHeadersWithoutParams = {
    'Content-type': 'application/json',
    'Accept': 'application/json',
  };

  Future<LoginModel> loginAPI(String userName, String password) async {
    try {
      dynamic body = {"userName": userName, "password": password};

      final response = await http
          .post(
            Uri.parse(loginApiUrl),
            headers: requestHeadersWithoutParams,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $loginApiUrl");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return LoginModel.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(
            "${LisString.errorMessageOnAPICalledFailed}. Code: ${response.statusCode}");
      }
    } on Exception catch (_) {
      rethrow;
    }
  }

  Future<OTPVerifyModel> otpVerifyAPI(
      String otp, String token, String lisVersion) async {
    dynamic body = {"otp": otp, "lisVersion": lisVersion};
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(otpVerifyApiUrl),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $otpVerifyApiUrl");
        //debugPrint("Body: ${jsonEncode(body)}");
        debugPrint("Response: ${response.body}");
        return OTPVerifyModel.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<SystemRegistrationResponse> registerSystem(String systemCode) async {
    dynamic body = {"systemCode": systemCode};
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(registerSystemApiUrl),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return SystemRegistrationResponse.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<SystemRegistrationStatusResponse> getSystemRegistrationStatus(
      String registrationId) async {
    dynamic body = {"systemRegistrationId": registrationId};
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(registerSystemStatusApiUrl),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return SystemRegistrationStatusResponse.fromJson(
            jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BarcodeDetailsResponse> getBarcodeTests(String barcode) async {
    dynamic body = {"barCode": barcode};
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getBarcodeDetailsAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return BarcodeDetailsResponse.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<void> addResultLog(BarcodeResultRequest body) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(logResultAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<EquipmentModel> getEquipmentList() async {
    dynamic body = {"customerId": _sharedPreferenceData.getUserId()};
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeadersWithToken = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(Uri.parse(machinesFromApi),
              headers: requestHeadersWithToken, body: jsonEncode(body))
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $machinesFromApi");
        //debugPrint("Token: $token");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return EquipmentModel.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<AddMachineResponse> addMachine(Analyser labMachine) async {
    dynamic body = labMachine.toJson();
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addMachineApiUrl),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addMachineApiUrl");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return AddMachineResponse.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<AnalyserListResponse> getAllAnalysersForCenter() async {
    final Box appSettingsStorageBox = Hive.box(StorageDefs.appSettings);
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = {
      "systemCode": appSettingsStorageBox.get(StorageDefs.fieldSystemCode,
          defaultValue: "")
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(Uri.parse(syncMachineApiUrl),
              headers: requestHeaders, body: jsonEncode(body))
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Response: ${response.body}");
        return AnalyserListResponse.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //Edit Machine API
  Future<AddMachineResponse> editMachine(Analyser labMachine) async {
    dynamic body = labMachine.toJson();
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(editMachineAPIUrl),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return AddMachineResponse.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //Delete Machine API
  Future<AddMachineResponse> deleteMachine(
      {required String labId, required String machineId}) async {
    dynamic body = {
      "activeAndDeActive": false,
      "labId": labId,
      "machineId": machineId
    };
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(deleteMachineAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Token: $token");
        //debugPrint("Request: $deleteMachineAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return AddMachineResponse.fromJson(jsonDecode(response.body));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<ResponseWrapperSystemTest> getSystemTests() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(getSystemTestsUrl),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Token: $token");
        //debugPrint("Response: ${response.body}");
        // return ResponseWrapperSystemTest.fromJson(jsonDecode(response.body));
        return ResponseWrapperSystemTest.fromJson(decodeUtf8Json(response));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestBookingResponse> getBookings(
      int bookingTimeFrom, int bookingTimeTo, int pageNo) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = {
      "bookingTimeFrom": bookingTimeFrom,
      "bookingTimeTo": bookingTimeTo,
      "pageNo": pageNo,
      "pageSize": 25
    };

    if (await isConnected()) {
      try {
        MemCache().increaseActivityCounter();
        final response = await http
            .post(
              Uri.parse(getTestBookingsUrl),
              headers: requestHeaders,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: LisDimens.timeOutDuration));
        MemCache().decreaseActivityCounter();
        if (response.statusCode == LisDimens.successCodeOk) {
          //return TestBookingResponse.fromJson(jsonDecode(response.body));
          return TestBookingResponse.fromJson(decodeUtf8Json(response));
        } else {
          return Future.error(LisString.errorMessageOnAPICalledFailed);
        }
      } on SocketException catch (e) {
        // Handle network exceptions here
        MemCache().decreaseActivityCounter();
        print('SocketException occurred: $e');
        return Future.error(LisString.noInternet);
      } on TimeoutException catch (e) {
        MemCache().decreaseActivityCounter();
        // Handle timeout exceptions here
        print('TimeoutException occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      } on Exception catch (e) {
        // Handle other exceptions here
        MemCache().decreaseActivityCounter();
        print('Exception occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestBookingResponse> getBookingsNew(
      int bookingTimeFrom, int bookingTimeTo, int pageNo, String hmisNo) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = {
      "bookingTimeFrom": bookingTimeFrom,
      "bookingTimeTo": bookingTimeTo,
      "pageNo": pageNo,
      "pageSize": 25,
      "hmisNumber": hmisNo
    };

    if (await isConnected()) {
      try {
        MemCache().increaseActivityCounter();
        final response = await http
            .post(
              Uri.parse(getTestBookingsUrlNew),
              headers: requestHeaders,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: LisDimens.timeOutDuration));
        MemCache().decreaseActivityCounter();
        if (response.statusCode == LisDimens.successCodeOk) {
          //print("PAtientList Response: " + response.body);
          //return TestBookingResponse.fromJson(jsonDecode(response.body));
          return TestBookingResponse.fromJson(decodeUtf8Json(response));
        } else {
          return Future.error(LisString.errorMessageOnAPICalledFailed);
        }
      } on SocketException catch (e) {
        // Handle network exceptions here
        MemCache().decreaseActivityCounter();
        print('SocketException occurred: $e');
        return Future.error(LisString.noInternet);
      } on TimeoutException catch (e) {
        MemCache().decreaseActivityCounter();
        // Handle timeout exceptions here
        print('TimeoutException occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      } on Exception catch (e) {
        // Handle other exceptions here
        MemCache().decreaseActivityCounter();
        print('Exception occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BookingDetailsResponse> getBookingDetails(String bookingTestId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = {"bookingTestId": bookingTestId};

    if (await isConnected()) {
      try {
        MemCache().increaseActivityCounter();
        final response = await http
            .post(
              Uri.parse(getTestBookingDetailssUrl),
              headers: requestHeaders,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: LisDimens.timeOutDuration));
        MemCache().decreaseActivityCounter();
        if (response.statusCode == LisDimens.successCodeOk) {
          print("RESULT DATA-------------: ${response.body}");
          //return BookingDetailsResponse.fromJson(jsonDecode(response.body));
          return BookingDetailsResponse.fromJson(decodeUtf8Json(response));
        } else {
          return Future.error(LisString.errorMessageOnAPICalledFailed);
        }
      } on SocketException catch (e) {
        // Handle network exceptions here
        MemCache().decreaseActivityCounter();
        print('SocketException occurred: $e');
        return Future.error(LisString.noInternet);
      } on TimeoutException catch (e) {
        MemCache().decreaseActivityCounter();
        // Handle timeout exceptions here
        print('TimeoutException occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      } on Exception catch (e) {
        // Handle other exceptions here
        MemCache().decreaseActivityCounter();
        print('Exception occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  updateBookingSyncStatus(UpdateBookingSyncStatusRequest body) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(syncBookingUpdateStatusUrl),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Token: $token");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        // return TestBookingResponse.fromJson(jsonDecode(response.body));
        return TestBookingResponse.fromJson(decodeUtf8Json(response));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //Master Test List
  Future<MasterTestModel> getMasterTestList() async {
    String token = _sharedPreferenceData.getUserToken();
    debugPrint("Token### :$token");
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = {"groupId": _sharedPreferenceData.getUserGroupId()};

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(getMasterTestListApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getMasterTestListApi");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        //return MasterTestModel.fromJson(jsonDecode(response.body));
        return MasterTestModel.fromJson(decodeUtf8Json(response));
      } else {
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //Add Machine Test API
  Future<AddMachineTestResponse> addMachineTest(TestForAnalyser request) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = request.toJson();

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addMachineTestApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addMachineTestApi");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return AddMachineTestResponse.fromJson(jsonDecode(response.body));
      } else {
        //debugPrint("Request: $addMachineTestApi");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<MasterTestModel> removeMachineTest(
    machineTestId,
  ) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = {
      "activeAndDeActive": false,
      "lisMachineId": machineTestId,
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(removeMachineTestApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addMachineTestApi");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return MasterTestModel.fromJson(jsonDecode(response.body));
      } else {
        //debugPrint("Request: $addMachineTestApi");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<SaveTestResultResponse> saveTestResult(
      SaveTestResultRequest request) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    debugPrint("Token : $token");
    dynamic body = request.toJson();

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(saveTestResultApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $saveTestResultApi");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(saveTestResultApi, response.body, type: "I");
        //return SaveTestResultResponse.fromJson(jsonDecode(response.body));
        return SaveTestResultResponse.fromJson(decodeUtf8Json(response));
      } else {
        LogStore().addLog(saveTestResultApi, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<SaveTestResultResponse> authorizeTestResult(
      String testResultId, int authenticationType) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = {
      "testResultId": testResultId,
      "authenticationType": authenticationType
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(authorizeTestResultApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $authorizeTestResultApi");
        debugPrint("Body: ${jsonEncode(body)}");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(authorizeTestResultApi, response.body, type: "I");
        //return SaveTestResultResponse.fromJson(jsonDecode(response.body));
        return SaveTestResultResponse.fromJson(decodeUtf8Json(response));
      } else {
        LogStore().addLog(authorizeTestResultApi, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<SaveTestResultResponse> addMasterTest(MasterTest? masterTest) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = masterTest!.toJson();

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addMasterTestAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addMasterTestAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(addMasterTestAPI, response.body, type: "I");
        return SaveTestResultResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<SaveTestResultResponse> updateMasterTest(
      MasterTest? masterTest) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };
    dynamic body = masterTest!.toJson();

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(updateMasterTestAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $updateMasterTestAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return SaveTestResultResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<VerifyTokenResponse> varifyToken() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .get(
            Uri.parse(validateTokenApi),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(validateTokenApi, response.body, type: "I");
        return VerifyTokenResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(validateTokenApi, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //add master test comment API
  Future<MasterCommentModel> addMasterTestComment(String commentHtml,
      commentJson, commentPlan, int crmTestId, String? tableJson) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "commentHtml": commentHtml,
      "commentJson": commentJson,
      "commentPlan": commentPlan,
      "crmTestId": crmTestId,
      "tableJson": tableJson
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addMasterTestCommentAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addMasterTestCommentAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterCommentModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get master test comment list API
  Future<MasterCommentModel> getMasterTestCommentList(int crmTestId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"crmTestId": crmTestId};

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(getMasterTestCommentAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().increaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getMasterTestCommentAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterCommentModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //update master test comment API
  Future<MasterCommentModel> updateMasterTestComment(String commentHtml,
      commentJson, commentPlan, masterCommentId, String? tableJson) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "commentHtml": commentHtml,
      "commentJson": commentJson,
      "commentPlan": commentPlan,
      "masterCommentId": masterCommentId,
      "tableJson": tableJson
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(updateMasterCommentAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $updateMasterCommentAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterCommentModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //remove master comment
  Future<MasterCommentModel> removeMasterComment(String masterCommentId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"masterCommentId": masterCommentId};

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(removeMasterCommentAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $removeMasterCommentAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterCommentModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get all master test comment list API
  Future<MasterCommentModel> getAllMasterTestComment() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .get(
            Uri.parse(getAllMasterCommentAPI),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getAllMasterCommentAPI");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterCommentModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get all master interpretation list API
  Future<MasterInterpretationModel> getAllMasterInterPretation() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .get(
            Uri.parse(getAllMasterInterpretationAPI),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getAllMasterInterpretationAPI");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterInterpretationModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //add master interpretation API
  Future<MasterInterpretationModel> addMasterInterpretation(
      MasterInterpretation body) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addMasterInterpretationAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addMasterInterpretationAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterInterpretationModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //remove master interpretation
  Future<MasterInterpretationModel> removeMasterInterpretation(
      String masterInterpretationId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"interpretationId": masterInterpretationId};

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(removeMasterInterpretationAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $removeMasterInterpretationAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterInterpretationModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //update master interpretation
  Future<MasterInterpretationModel> updateMasterInterpretation(
      MasterInterpretation body) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(updateMasterInterpretationAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $updateMasterInterpretationAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterInterpretationModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //Remove test range
  Future<BaseResponseModel> removeTestRange(String lisTestNormalId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"lisTestNormalId": lisTestNormalId};

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(removeTestRangeAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $removeTestRangeAPI");
        // debugPrint("Body: ${jsonEncode(body)}");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $removeTestRangeAPI");
        debugPrint("Body: ${jsonEncode(body)}");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get test booking result
  Future<BookingTestResultModel> getTestBookingResult(
      String testBookingId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"testBookingId": testBookingId};

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(getBookingTestResultAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getBookingTestResultAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        //return BookingTestResultModel.fromJson(jsonDecode(response.body));
        return BookingTestResultModel.fromJson(decodeUtf8Json(response));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get master profile
  Future<MasterProfileModel> getMasterProfileData() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .get(
            Uri.parse(getMasterProfileAPI),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getMasterProfileAPI");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterProfileModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //add master profile
  Future<MasterProfileModel> addMasterProfile(
      MasterProfile masterProfile) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = masterProfile.toJson();

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addMasterProfileAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addMasterProfileAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterProfileModel.fromJson(jsonDecode(response.body));
      } else {
        //debugPrint("Request: $addMasterProfileAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //remove master profile
  Future<MasterProfileModel> removeMasterProfile(
      MasterProfile masterProfile) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"masterProfileId": masterProfile.masterProfileId};

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(removeMasterProfileAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $removeMasterProfileAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterProfileModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get sample test list
  Future<SampleTestModel> getAllSampleTest() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .get(
            Uri.parse(getAllTestSampleAPI),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getAllTestSampleAPI");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return SampleTestModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get all deparments list
  Future<MasterDepartmentModel> getAllDepartments() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .get(
            Uri.parse(getAllDeparmentsAPI),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $getAllDeparmentsAPI");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return MasterDepartmentModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //get all deparments list
  Future<BaseResponseModel> addPatientAndTestResult(Patient patient) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = patient.toJson();

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addPatientAndTestResultAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addPatientAndTestResultAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        //debugPrint("Request: $addPatientAndTestResultAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardResponse> getDashboardData(int fromDate, int toDate) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "fromDate": fromDate,
      "masterTestDepartmentId": "",
      "toDate": toDate
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(dashboardResultAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        //debugPrint("Request: $addPatientAndTestResultAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return DashboardResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        //debugPrint("Request: $addPatientAndTestResultAPI");
        //debugPrint("Body: ${jsonEncode(body)}");
        //debugPrint("Response: ${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> uploadAttachment(
      String bookingTestId, documentData, documentType) async {
    try {
      String token = _sharedPreferenceData.getUserToken();
      Map<String, String> requestHeaders = {
        'Content-type': 'application/json',
        'Accept': 'application/json',
        'Authorization': "Bearer $token",
      };

      dynamic body = {
        "bookingTestId": bookingTestId,
        "documentData": documentData,
        "documentType": documentType
      };
      if (await isConnected()) {
        MemCache().increaseActivityCounter();
        final response = await http
            .post(
              Uri.parse(documentAttachmentAPI),
              headers: requestHeaders,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: LisDimens.timeOutDuration));
        MemCache().decreaseActivityCounter();
        if (response.statusCode == LisDimens.successCodeOk) {
          //debugPrint("Request: $documentAttachmentAPI");
          //debugPrint("Body: ${jsonEncode(body)}");
          //debugPrint("Response: ${response.body}");
          LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
          return BaseResponseModel.fromJson(jsonDecode(response.body));
        } else {
          LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
          //debugPrint("Request: $documentAttachmentAPI");
          //debugPrint("Body: ${jsonEncode(body)}");
          //debugPrint("Response: ${response.body}");
          return Future.error(LisString.errorMessageOnAPICalledFailed);
        }
      } else {
        return Future.error(LisString.noInternet);
      }
    } on TimeoutException {
      MemCache().decreaseActivityCounter();
      return Future.error(LisString.errorMessageOnAPICalledFailed);
    } on SocketException {
      MemCache().decreaseActivityCounter();
      return Future.error(LisString.errorMessageOnAPICalledFailed);
    } on HttpException {
      MemCache().decreaseActivityCounter();
      return Future.error(LisString.errorMessageOnAPICalledFailed);
    } on FormatException {
      MemCache().decreaseActivityCounter();
      return Future.error(LisString.errorMessageOnAPICalledFailed);
    } catch (e) {
      MemCache().decreaseActivityCounter();
      return Future.error(LisString.errorMessageOnAPICalledFailed);
    }
  }

  Future<DownloadDocumentResponse> downloadAttachment(
      String bookingTestId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "testBookingId": bookingTestId,
    };
    if (await isConnected()) {
      try {
        MemCache().increaseActivityCounter();
        final response = await http
            .post(
              Uri.parse(downloadAttachmentAPI),
              headers: requestHeaders,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: LisDimens.timeOutDuration));
        MemCache().increaseActivityCounter();
        if (response.statusCode == LisDimens.successCodeOk) {
          //debugPrint("Request: $documentAttachmentAPI");
          //debugPrint("Body: ${jsonEncode(body)}");
          //debugPrint("Response: ${response.body}");

          return DownloadDocumentResponse.fromJson(jsonDecode(response.body));
        } else {
          LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
          //debugPrint("Request: $documentAttachmentAPI");
          //debugPrint("Body: ${jsonEncode(body)}");
          //debugPrint("Response: ${response.body}");
          return Future.error(LisString.errorMessageOnAPICalledFailed);
        }
      } on SocketException catch (e) {
        // Handle network exceptions here
        MemCache().decreaseActivityCounter();
        print('SocketException occurred: $e');
        return Future.error(LisString.noInternet);
      } on TimeoutException catch (e) {
        // Handle timeout exceptions here
        MemCache().decreaseActivityCounter();
        print('TimeoutException occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      } on Exception catch (e) {
        // Handle other exceptions here
        MemCache().decreaseActivityCounter();
        print('Exception occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<FilterPatientByBooking> findPatientByBooking(
      String orderNumber) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "orderNumber": orderNumber,
    };
    if (await isConnected()) {
      try {
        MemCache().increaseActivityCounter();
        final response = await http
            .post(
              Uri.parse(filterPatientByBookingAPI),
              headers: requestHeaders,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: LisDimens.timeOutDuration));
        MemCache().decreaseActivityCounter();
        if (response.statusCode == LisDimens.successCodeOk) {
          //debugPrint("Request: $documentAttachmentAPI");
          //debugPrint("Body: ${jsonEncode(body)}");
          //debugPrint("Response: ${response.body}");

          return FilterPatientByBooking.fromJson(jsonDecode(response.body));
        } else {
          LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
          //debugPrint("Request: $documentAttachmentAPI");
          //debugPrint("Body: ${jsonEncode(body)}");
          //debugPrint("Response: ${response.body}");
          return Future.error(LisString.errorMessageOnAPICalledFailed);
        }
      } on SocketException catch (e) {
        // Handle network exceptions here
        MemCache().decreaseActivityCounter();
        print('SocketException occurred: $e');
        return Future.error(LisString.noInternet);
      } on TimeoutException catch (e) {
        // Handle timeout exceptions here
        MemCache().decreaseActivityCounter();
        print('TimeoutException occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      } on Exception catch (e) {
        // Handle other exceptions here
        MemCache().decreaseActivityCounter();
        print('Exception occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> removeAttachment(String testBookingId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "testBookingId": testBookingId,
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(removeDocumentAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().increaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<ImportantRemarkModel> addImportantRemark(
      String testBookingId, String remark) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "bookingTestId": testBookingId,
      "importantRemarkText": remark
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(addImportantRemarkAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return ImportantRemarkModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<ImportantRemarkModel> getImportantRemark(String testBookingId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "bookingTestId": testBookingId,
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(getImportantRemarkAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return ImportantRemarkModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> removeImportantRemark(
      String importantRemarkId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "importantRemarkId": importantRemarkId,
    };
    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(
            Uri.parse(removeImportantRemarkAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      MemCache().decreaseActivityCounter();
      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DownloadDocumentResponse> downloadBookingAttachment(
      String bookingAttachmentId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "bookingAttachmentId": bookingAttachmentId,
    };
    if (await isConnected()) {
      try {
        MemCache().increaseActivityCounter();
        final response = await http
            .post(
              Uri.parse(getBookingDocumentsAPI),
              headers: requestHeaders,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: LisDimens.timeOutDuration));
        MemCache().increaseActivityCounter();
        if (response.statusCode == LisDimens.successCodeOk) {
          // debugPrint("Request: $getBookingDocumentsAPI");
          // debugPrint("Body: ${jsonEncode(body)}");
          // debugPrint("Response: ${response.body}");

          return DownloadDocumentResponse.fromJson(jsonDecode(response.body));
        } else {
          LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
          debugPrint("Request: $getBookingDocumentsAPI");
          debugPrint("Body: ${jsonEncode(body)}");
          debugPrint("Response: ${response.body}");
          return Future.error(LisString.errorMessageOnAPICalledFailed);
        }
      } on SocketException catch (e) {
        // Handle network exceptions here
        MemCache().decreaseActivityCounter();
        print('SocketException occurred: $e');
        return Future.error(LisString.noInternet);
      } on TimeoutException catch (e) {
        // Handle timeout exceptions here
        MemCache().decreaseActivityCounter();
        print('TimeoutException occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      } on Exception catch (e) {
        // Handle other exceptions here
        MemCache().decreaseActivityCounter();
        print('Exception occurred: $e');
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<StockInHandListModel> getStockInHandList(String warehouseId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "warehouseId": warehouseId,
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(Uri.parse(getStockInHandListAPI),
              headers: requestHeaders, body: jsonEncode(body))
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getStockInHandListAPI");
        // debugPrint("Body : ${jsonEncode(body)}");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return StockInHandListModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<StockInListModel> getStockInList(int fromDate, int toDate,
      String vendorId, int pageNo, int pageSize) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    // "fromDate": 0,
    // "pageNo": 0,
    // "pageSize": 0,
    // "receivedBy": "string",
    // "toDate": 0,
    // "vendorId": "string"

    dynamic body = {
      "fromDate": fromDate,
      "toDate": toDate,
      "vendorId": vendorId,
      "pageNo": pageNo,
      "pageSize": pageSize,
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(Uri.parse(getStockInListAPI),
              headers: requestHeaders, body: jsonEncode(body))
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getStockInListAPI");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return StockInListModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<StockOutListModel> getStockOutList(int fromDate, int toDate,
      String issueBy, int pageNo, int pageSize, String warehouseId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    //   {
//   "fromDate": 0,
//"toDate": 0,//
//   "issueBy": "string",
//   "pageNo": 0,
//   "pageSize": 0,
//
//   "warehouseId": "string"
// }
    dynamic body = {
      "fromDate": fromDate,
      "toDate": toDate,
      "issueBy": issueBy,
      "pageNo": pageNo,
      "pageSize": pageSize,
      "warehouseId": warehouseId,
    };

    if (await isConnected()) {
      MemCache().increaseActivityCounter();
      final response = await http
          .post(Uri.parse(getStockOutListAPI),
              headers: requestHeaders, body: jsonEncode(body))
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));
      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getStockOutListAPI");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return StockOutListModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(updateMasterTestAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //getStockInListAPI

  Future<WarehouseListModel> getWarehouseList() async {
    String token = _sharedPreferenceData.getUserToken();
    String centerId = _sharedPreferenceData.getCenterID();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "centerId": centerId,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getWarehouseListAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getWarehouseListAPI");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return WarehouseListModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getWarehouseListAPI");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWarehouseListAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<VendorListModel> getVendorList() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getVendorListAPI),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getVendorListAPI");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return VendorListModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getVendorListAPI");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWarehouseListAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<ItemListModel> getItemList(String warehouseId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "warehouseId": warehouseId,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getIteListAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getIteListAPI");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return ItemListModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getIteListAPI");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWarehouseListAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> materialInAPICall(
      MaterialAddModel materialAddModel) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = materialAddModel.toJson();

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(materialInAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $materialInAPI");
        // debugPrint("Body : ${jsonEncode(body)}");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $materialInAPI");
        debugPrint("Body : ${jsonEncode(body)}");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWarehouseListAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> materialIssueAPICall(
      MaterialIssueModel materialIssueModel) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = materialIssueModel.toJson();

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(issueMaterialAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $issueMaterialAPI");
        // debugPrint("Body : ${jsonEncode(body)}");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(updateMasterTestAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $issueMaterialAPI");
        debugPrint("Body : ${jsonEncode(body)}");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWarehouseListAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<WorkListModel> getWorkListAPICall(
      int fromDate, int toDate, String barcode, String? centerName) async {
    if (centerName!.toLowerCase() == "all center") {
      centerName = null;
    }

    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "fromDate": fromDate,
      "masterTestDepartmentId": null,
      "toDate": toDate,
      "barCode": barcode,
      "centerName": centerName
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getWorkListAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getWorkListAPI");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return WorkListModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getWorkListAPI");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<QualityControlModel> getQualithyControlListAPI(
      int fromDate, int toDate, String machineId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "fromDate": fromDate,
      "machineId": machineId,
      "toDate": toDate
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getQualityControlList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getQualityControlList");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return QualityControlModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getQualityControlList");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getQualityControlList, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> addQualithyControlAPI(String machineId, int date,
      List<String> attachment, String description) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "machineId": machineId,
      "qcDate": date,
      "qcImage": attachment,
      "qcRemark": description
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(addQualityControl),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $addQualityControl");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $addQualityControl");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<WorkListModel> searchByBarcodeAPI(String barcode) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"barCode": barcode};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(barcodeSearchAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $barcodeSearchAPI");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return WorkListModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $barcodeSearchAPI");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<WorkListModel> worksheetSearchByBarcodeAPI(String barcode) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"barCode": barcode};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(worklistSearchByBarcode),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $worklistSearchByBarcode");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        //return WorkListModel.fromJson(jsonDecode(response.body));
        return WorkListModel.fromJson(decodeUtf8Json(response));
      } else {
        debugPrint("Request: $worklistSearchByBarcode");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestBookingResponse> getPatientListByBarcodeAPI(String barcode,
      String crmId, int fromDate, int toDate, String centerName) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "barcode": barcode,
      "crmId": crmId,
      "fromDate": fromDate,
      "toDate": toDate,
      "centerName": centerName,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getPatientDetailsByBarcodeAndTest),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getPatientDetailsByBarcodeAndTest");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        //return TestBookingResponse.fromJson(jsonDecode(response.body));
        return TestBookingResponse.fromJson(decodeUtf8Json(response));
      } else {
        debugPrint("Request: $getPatientDetailsByBarcodeAndTest");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<CenterNameModel> getCenterNameListAPI() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getBookingCenterNameList),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getBookingCenterNameList");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return CenterNameModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getBookingCenterNameList");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<ProfileReportModel> getProfileReportListAPI(
      String centerName, int fromDate, toDate, String bookingType) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "centerName": centerName,
      "fromDate": fromDate,
      "toDate": toDate,
      "bookingType": bookingType
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getSummaryReport),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getSummaryReport");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return ProfileReportModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getSummaryReport");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<ProfileReportModel> getTestWiseReportListAPI(
      int fromDate, toDate) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"centerName": "", "fromDate": fromDate, "toDate": toDate};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getTestCountReportAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        // debugPrint("Request: $getTestCountReportAPI");
        // debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return ProfileReportModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getTestCountReportAPI");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestNameModel> getTestNameListAPI() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getTestNameList),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getTestNameList");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return TestNameModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getTestNameList");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestWiseReportModel> getTestWiseReportList(
      int fromDate, int toDate, String crmId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"crmId": crmId, "fromDate": fromDate, "toDate": toDate};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getTestReportListData),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getTestReportListData");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return TestWiseReportModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getTestReportListData");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardCountResponse> getTestCountForKey(
      String key, int fromDate, int toDate, String center) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (center.toLowerCase() == "all center") {
      center = "";
    }

    dynamic body = {
      "centerName": center,
      "fromDate": fromDate,
      "toDate": toDate,
      "paramName": key
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getTestCountForKeyApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return DashboardCountResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardTestListResponse> getDashboardTestsListV2(
      int fromDate, int toDate, String center, String barcode) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (center.toLowerCase() == "all center") {
      center = "";
    }

    dynamic body = {
      "centerName": center,
      "fromDate": fromDate,
      "toDate": toDate,
      "paramName": "",
      "barcode": barcode
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getDashboardTestsList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return DashboardTestListResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardPatientListResponse> getDashboardPatientsListV2(
      int fromDate, int toDate, String center, String barcode) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (center.toLowerCase() == "all center") {
      center = "";
    }

    dynamic body = {
      "centerName": center,
      "fromDate": fromDate,
      "toDate": toDate,
      "paramName": "",
      "barcode": barcode
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getDashboardPatientsList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("request: $getDashboardPatientsList");
        print("PatientList: ${response.body}");
        return DashboardPatientListResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<ResultAuditModel> getResultAuditList(String testId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"lisTestInformationId": testId};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getResultAuditReport),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return ResultAuditModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardPatientListResponse> getDashboardProvisionalPatientsListV2(
      int fromDate, int toDate, String center, String barcode) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (center.toLowerCase() == "all center") {
      center = "";
    }

    dynamic body = {
      "centerName": center,
      "fromDate": fromDate,
      "toDate": toDate,
      "paramName": "",
      "barcode": barcode
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getProvisionalWorksheetList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return DashboardPatientListResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardPatientListResponse> getDashboardFinalPatientsListV2(
      int fromDate, int toDate, String center, String barcode) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (center.toLowerCase() == "all center") {
      center = "";
    }

    dynamic body = {
      "centerName": center,
      "fromDate": fromDate,
      "toDate": toDate,
      "paramName": "",
      "barcode": barcode
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getFinalWorksheetList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return DashboardPatientListResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardPatientListResponse> getPatientHistoryAPI(
      String hmisNo) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "hmisNumber": hmisNo,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getPatientHistoryList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return DashboardPatientListResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<PatientHistoryResultModel> getPatientHistoryResultAPI(
      String bookingId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "bookingTestId": bookingId,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getPatientHistoryResultList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getPatientHistoryResultList");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return PatientHistoryResultModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<RejectedSampleModel> getRejectedSampleListAPI(
      int fromDate, int toDate) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"fromDate": fromDate, "toDate": toDate};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getRejectedSampleList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getRejectedSampleList");
        debugPrint("Body: $body");
        //debugPrint("Response: ${response.body}");
        //log("ReceiveCancelImage ${requestModel.packetPhoto}");
        log("Reject Response ${response.body}");

        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return RejectedSampleModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<DashboardPatientListResponse> getPatientCountDetailsAPI(String barcode,
      String centerName, String paramName, int fromDate, int toDate) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "barcode": "",
      "centerName": centerName,
      "paramName": paramName,
      "fromDate": fromDate,
      "toDate": toDate
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getPatientCountDetails),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return DashboardPatientListResponse.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> bulkTestAuthonticationAPI(
      int fromDate, int toDate, String centerName) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "centerName": centerName,
      "fromDate": fromDate,
      "toDate": toDate
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(bulkAuthonticationAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Res${response.body}");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<UploadCSVFileModel> uploadCSVFile(File csvFile) async {
    String token = _sharedPreferenceData.getUserToken();

    // Define request headers
    Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    // Create multipart request
    var request = http.MultipartRequest('POST', Uri.parse(uploadCSVFileAPI));

    // Add headers to the multipart request
    request.headers.addAll(requestHeaders);

    // Add CSV file to the multipart request
    //var fileStream = http.ByteStream(csvFile.openRead());
    //var length = await csvFile.length();
    // var multipartFile = http.MultipartFile('csvFile', fileStream, length,
    //     filename: csvFile.path.split("/").last);
    // request.files.add(multipartFile);

    var multipartFile = await http.MultipartFile.fromPath('file', csvFile.path);
    request.files.add(multipartFile);

    // Send request
    try {
      var response = await request.send();

      // Read response
      if (response.statusCode == LisDimens.successCodeOk) {
        var responseBody = await response.stream.bytesToString();
        LogStore().addLog(getWorkListAPI, responseBody, type: "I");
        print("Success Res $responseBody");
        return UploadCSVFileModel.fromJson(jsonDecode(responseBody));
      } else {
        var errorBody = await response.stream.bytesToString();
        LogStore().addLog(addQualityControl, errorBody, type: "E");
        print("Error Res $errorBody");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } catch (e) {
      print("Error: $e");
      return Future.error(LisString.errorMessageOnAPICalledFailed);
    }
  }

  Future<IGRABulkTestAuthenticationModel> igraBulkTestAuthonticationAPI(
      List<String> listPatientBookingId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "bookingTestIdList": listPatientBookingId,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(bulkAuthenticationListApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Buld Patient List${response.body}");
        return IGRABulkTestAuthenticationModel.fromJson(
            jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<LabTechnicianUsersModel> getLabTechnicianListAPI() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getLabTechnicianUserListApi),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Res${response.body}");
        return LabTechnicianUsersModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<LabTechnicianModel> removeLabTechnitianAPICall(String userName) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"userName": userName};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(removeLabTechnicianApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Res${response.body}");
        return LabTechnicianModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<LabTechnicianDepartmentModel>
      getLabTechnitianDepartmendsAPICall() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getLabTechnicianDeoartmentsApi),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Res LT Dep${response.body}");
        return LabTechnicianDepartmentModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LT Dep${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<LabTechnicianModel> addLabTechnician(
      String address,
      departmentCode,
      dob,
      emailId,
      firstName,
      gender,
      lastName,
      mobileNumber,
      password,
      userId,
      userType) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "address": address,
      "departmentCode": int.parse(departmentCode),
      "dob": dob,
      "emailId": emailId,
      "firstName": firstName,
      "gender": gender,
      "lastName": lastName,
      "mobileNumber": mobileNumber,
      "password": password,
      "userId": userId,
      "userType": userType
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(addLabTechnicianApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Res${response.body}");
        return LabTechnicianModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //     {
//   "address": "string",
//   "departmentCode": 0,
//   "dob": "string",
//   "emailId": "string",
//   "firstName": "string",
//   "gender": "string",
//   "lastName": "string",
//   "mobileNumber": "string",
//   "password": "string",
//   "userId": "string",
//   "userType": "string"
// }

  Future<LabTechnicianModel> updateLabTechnician(
      String address,
      departmentCode,
      dob,
      emailId,
      firstName,
      gender,
      lastName,
      mobileNumber,
      password,
      userId,
      userType) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "address": address,
      "departmentCode": int.parse(departmentCode),
      "dob": dob,
      "emailId": emailId,
      "firstName": firstName,
      "gender": gender,
      "lastName": lastName,
      "mobileNumber": mobileNumber,
      "password": password,
      "userId": userId,
      "userType": userType
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(updateLabTechnicianApi),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Res${response.body}");
        return LabTechnicianModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<LTUserDetailsModel> getLabTechnicianDetails(String userId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"userId": userId};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getLabTechnicianDetailsAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Success Res LT Details${response.body}");
        return LTUserDetailsModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LT DETAILS${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<IGRABulkTestAuthenticationModel> getSendResultDataToCRM(
      List<String> testResultIds) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"listTestResultId": testResultIds};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(previewReportDataAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        // print("Request URL $previewReportDataAPI");
        // print("Success Res ${response.body}");
        return IGRABulkTestAuthenticationModel.fromJson(
            jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        // print("Error Res LT DETAILS${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> addTestInTestWiseReport(
      String crmId, String testName) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"crmId": crmId, "testName": testName};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(addTestInTestWiseReportAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Request URL $addTestInTestWiseReportAPI");
        print("Success Res ${response.body}");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LT DETAILS${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> saveUpdateCytoHistoDetailsAPI(String bookingInfoId,
      String testInfoId, String biopsyNo, int noOfBlock, int noOfSlide) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "biopsyNo": biopsyNo,
      "bookingInfoId": bookingInfoId,
      "noOfBlock": noOfBlock,
      "noOfSalid": noOfSlide,
      "testInfoId": testInfoId
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(saveUpdateCytoHistoDetails),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Request URL $addTestInTestWiseReportAPI");
        print("Success Res ${response.body}");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LT DETAILS${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<CytoHistoModel> getCytoHistoDetailsAPI(String bookingInfoId,
      String testInfoId, String biopsyNo, int noOfBlock, int noOfSlide) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "biopsyNo": biopsyNo,
      "bookingInfoId": bookingInfoId,
      "noOfBlock": noOfBlock,
      "noOfSalid": noOfSlide,
      "testInfoId": testInfoId
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getCytoHistoDetails),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Request URL $addTestInTestWiseReportAPI");
        print("Success Res ${response.body}");
        return CytoHistoModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LT DETAILS${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<InternalRemarkAuditModel> getInternalRemarkAudit(
      String bookingTestId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"bookingTestId": bookingTestId};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getInternalRemarkAuditAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Request URL $getInternalRemarkAuditAPI");
        print("Success Res ${response.body}");
        return InternalRemarkAuditModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LT DETAILS${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<HistoCytoSummaryModel> getHistoCytoSummary(
      int fromDate, toDate) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "bookingType": "",
      "centerName": "",
      "fromDate": fromDate,
      "toDate": toDate
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getHistoCytoSummaryReportAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Request URL $getHistoCytoSummaryReportAPI");
        print("Success Res ${response.body}");
        return HistoCytoSummaryModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LT DETAILS${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<VersionUpdateModel> getLISVersionUpdateAPI(String version) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "lisVersion": version,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(versionUpdateAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Request URL $versionUpdateAPI");
        print("Success Res ${response.body}");
        return VersionUpdateModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LIS Update${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<HistoCytoAuditModel> histoCytoAuditReport(String testInfoId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "testInfoId": testInfoId,
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(histoCytoAuditReportAPI),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        print("Request URL $histoCytoAuditReportAPI");
        print("Success Res ${response.body}");
        return HistoCytoAuditModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        print("Error Res LIS Update${response.body}");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestNameModel> getTestNameListForReport() async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getTestName),
            headers: requestHeaders,
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getTestName");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return TestNameModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getTestName");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestWiseReportModel> getPatientTestListForAdmin(
      int fromDate, int toDate, String crmId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"crmId": crmId, "fromDate": fromDate, "toDate": toDate};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getPatientTestReportListForAdmin),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getPatientTestReportListForAdmin");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return TestWiseReportModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getPatientTestReportListForAdmin");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<BaseResponseModel> verifyPatientTestForAdmin(
      List<Reports> patientTestList) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {
      "reports": patientTestList.map((report) => report.toJson()).toList()
    };

    // dynamic body = {"reports": patientTestList};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(saveVerifyPatientDataAdmin),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      debugPrint("Body: $body");

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $saveVerifyPatientDataAdmin");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return BaseResponseModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $saveVerifyPatientDataAdmin");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  Future<TestWiseReportModel> getPatientTestListForDoctor(
      int fromDate, int toDate, String crmId) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"crmId": crmId, "fromDate": fromDate, "toDate": toDate};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getPatientTestReportForDoctor),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getPatientTestReportForDoctor");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return TestWiseReportModel.fromJson(jsonDecode(response.body));
      } else {
        debugPrint("Request: $getPatientTestReportForDoctor");
        debugPrint("Response: ${response.body}");
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }

  //Get Critical Patient List

  Future<RejectedSampleModel> getCriticalPatientDetailsAPI(
      int fromDate, int toDate) async {
    String token = _sharedPreferenceData.getUserToken();
    Map<String, String> requestHeaders = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': "Bearer $token",
    };

    dynamic body = {"fromDate": fromDate, "toDate": toDate};

    if (await isConnected()) {
      final response = await http
          .post(
            Uri.parse(getCriticalPatientList),
            headers: requestHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: LisDimens.timeOutDuration));

      if (response.statusCode == LisDimens.successCodeOk) {
        debugPrint("Request: $getCriticalPatientList");
        debugPrint("Body: $body");
        //debugPrint("Response: ${response.body}");
        //log("ReceiveCancelImage ${requestModel.packetPhoto}");
        log("Reject Response ${response.body}");

        LogStore().addLog(getWorkListAPI, response.body, type: "I");
        return RejectedSampleModel.fromJson(jsonDecode(response.body));
      } else {
        LogStore().addLog(addQualityControl, response.body, type: "E");
        return Future.error(LisString.errorMessageOnAPICalledFailed);
      }
    } else {
      return Future.error(LisString.noInternet);
    }
  }
}
