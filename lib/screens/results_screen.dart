import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/models/master_test_department.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/patient_test.dart';
import 'package:lis_desktop_app/models/save_test_result_request.dart';
import 'package:lis_desktop_app/models/test_help_value.dart';
import 'package:lis_desktop_app/models/test_result.dart';
import 'package:lis_desktop_app/models/test_value_range.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/comment_result_selection_screen.dart';
import 'package:lis_desktop_app/screens/generic_comment_result_selection_screen.dart';
import 'package:lis_desktop_app/screens/help_value_selection_screen.dart';
import 'package:lis_desktop_app/screens/patients/importent_remark.dart';
import 'package:lis_desktop_app/screens/reports/test_audit_report.dart';
import 'package:lis_desktop_app/screens/result/booking_remark_dialog.dart';
import 'package:lis_desktop_app/screens/result/cyto_histo_detail_screen.dart';
import 'package:lis_desktop_app/screens/result/reject_test_screen.dart';
import 'package:lis_desktop_app/screens/worklist/patient_history_screen.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/test_and_result_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/input_dialog.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:lis_desktop_app/widgets/blinking_widget.dart';
import 'package:lis_desktop_app/widgets/progress_dialog.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

class ResultsScreen extends StatefulWidget {
  final Patient patient;
  const ResultsScreen({super.key, required this.patient});

  @override
  State<StatefulWidget> createState() => ResultScreenState();
}

class ResultScreenState extends State<ResultsScreen> {
  late PlutoGridStateManager? stateManager;
  String rejectReason = "";
  //String _cultureFilter = "NA"; // default
  //int _cultureStatus = 0;
// add these in your State class
  Map<String, String> _cultureFilters =
      {}; // crmProfileId -> "NA"/"Negative"/"Positive"
  bool _filtersInitialized =
      false; // ensure we init filters once after hive is filled
  // crmProfileId -> "NA"/"Positive"/"Negative"

  @override
  void initState() {
    super.initState();
    TestAndResultStore().getBox().clear();
    // final settings = Hive.box("settings");
    // _cultureFilter = settings.get("cultureFilter", defaultValue: "NA");
    // _cultureStatus = settings.get("cultureStatus", defaultValue: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width - 150,
                      child: Wrap(
                        runSpacing: 10,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              "Registration Date: ${DateFormat('dd MMM yy').format(widget.patient.getDateTime())}",
                              style:
                                  const TextStyle(color: LisColor.colorWhite),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              "UHID: ${widget.patient.opdIpd!}",
                              style:
                                  const TextStyle(color: LisColor.colorWhite),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              "Order Number: ${widget.patient.orderNumber!}",
                              style:
                                  const TextStyle(color: LisColor.colorWhite),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              "Patient Name: ${widget.patient.firstName!} ${widget.patient.lastName!}",
                              style:
                                  const TextStyle(color: LisColor.colorWhite),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              "Age: ${Commonfunctions.instance.getAgeRelative(widget.patient.dob)}",
                              style:
                                  const TextStyle(color: LisColor.colorWhite),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              "Gender ${widget.patient.gender!}",
                              style:
                                  const TextStyle(color: LisColor.colorWhite),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              widget.patient.registrationTypeName!,
                              style: TextStyle(
                                  color: widget.patient.registrationTypeName!
                                              .toString()
                                              .toLowerCase() ==
                                          "emergency"
                                      ? LisColor.colorRed
                                      : LisColor.colorWhite),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white10,
                                  blurRadius: 2.0,
                                ),
                              ],
                              color: Color.fromARGB(255, 33, 47, 60),
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                            ),
                            child: Text(
                              "Center:  ${widget.patient.centerName!}",
                              style:
                                  const TextStyle(color: LisColor.colorWhite),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await TestAndResultStore().getBox().clear();
                        },
                        icon: const Icon(
                          Icons.close,
                          color: LisColor.colorRed,
                        ))
                  ],
                ),
                const Divider(
                  color: Colors.white10,
                ),
                Row(
                  children: [
                    const Spacer(),
                    getFileAttachmentWidget(),
                    const SizedBox(
                      width: 10,
                    ),
                    Visibility(
                      //visible: SharedPreferenceData().getUserType() != 1,
                      visible: false,
                      child: Container(
                        decoration: BoxDecoration(
                          color: LisColor.backgroundColorLight,
                          border: Border.all(
                            color: Colors.white70,
                            width: 1.0,
                          ),
                        ),
                        child: IconButton(
                            onPressed: () {
                              // const String imageUrl =
                              //     'https://fastly.picsum.photos/id/28/4928/3264.jpg?hmac=GnYF-RnBUg44PFfU5pcw_Qs0ReOyStdnZ8MtQWJqTfA';

                              const String imageUrl =
                                  "https://cdn.syncfusion.com/content/PDFViewer/flutter-succinctly.pdf";

                              // const String imageUrl =
                              //     'https://www.orimi.com/pdf-test.pdf';

                              _showImagePopup(context, imageUrl);
                            },
                            icon: const Icon(
                              Icons.image,
                              color: LisColor.colorWhite,
                              size: 18,
                            )),
                      ),
                    ),
                    Visibility(
                      visible: SharedPreferenceData().getRoleCode() ==
                          LisConstants.labTechnician,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: ElevatedButton(
                          style: LisStyles.submitButtonStyle,
                          onPressed: () {
                            sendDataForPreviewPeport();
                          },
                          child: const Row(
                            children: <Widget>[
                              Icon(
                                Icons.preview,
                                color: Colors.white,
                                size: 12,
                              ),
                              SizedBox(
                                width: 3,
                              ),
                              Text(
                                "Preview Report",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Visibility(
                      visible: SharedPreferenceData().getRoleCode() ==
                              LisConstants.doctor ||
                          SharedPreferenceData().getRoleCode() ==
                              LisConstants.admin,
                      child: ElevatedButton(
                        style: LisStyles.submitButtonStyle,
                        onPressed: () {
                          if (widget.patient.opdIpd != null) {
                            showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                      child: PatientHistoryScreen(
                                        hmisNo: widget.patient.opdIpd!,
                                      ),
                                    ));
                          } else {
                            Commonfunctions.instance
                                .showDialogOk(context, 'No HMIS No found');
                          }
                        },
                        child: const Row(
                          children: <Widget>[
                            Icon(
                              Icons.history,
                              color: Colors.white,
                              size: 12,
                            ),
                            SizedBox(
                              width: 3,
                            ),
                            Text(
                              "Patient History",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton(
                      style: LisStyles.submitButtonStyle,
                      onPressed: () {
                        if (widget.patient.bookingRemark != null &&
                            widget.patient.bookingRemark!.isNotEmpty) {
                          showDialog(
                            context: context,
                            builder: (context) => FractionallySizedBox(
                              widthFactor: .4,
                              heightFactor: .4,
                              child: Dialog(
                                child: BookingRemarkDialog(
                                  patient: widget.patient,
                                ),
                              ),
                            ),
                          );
                        } else {
                          Commonfunctions.instance
                              .showDialogOk(context, 'No booking remark found');
                        }
                      },
                      child: const Row(
                        children: <Widget>[
                          Icon(
                            Icons.book_online,
                            color: Colors.white,
                            size: 12,
                          ),
                          SizedBox(
                            width: 3,
                          ),
                          Text(
                            'Booking Remark',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton(
                      style: LisStyles.submitButtonStyle,
                      onPressed: () {
                        // const String imageUrl =
                        //     'https://fastly.picsum.photos/id/28/4928/3264.jpg?hmac=GnYF-RnBUg44PFfU5pcw_Qs0ReOyStdnZ8MtQWJqTfA';

                        // const String imageUrl =
                        //     "https://cdn.syncfusion.com/content/PDFViewer/flutter-succinctly.pdf";
                        if (widget.patient.bookingAttachmentURL != null &&
                            widget.patient.bookingAttachmentURL
                                .toString()
                                .isNotEmpty) {
                          if (kIsWeb) {
                            openInNewTab(
                                widget.patient.bookingAttachmentURL.toString());
                            //openInNewTab(imageUrl);
                          } else {
                            _showImagePopup(context,
                                widget.patient.bookingAttachmentURL.toString());
                            //_showImagePopup(context, imageUrl);
                          }
                        } else {
                          Commonfunctions.instance.showDialogOk(
                              context, 'No booking attachment found');
                        }
                      },
                      child: const Row(
                        children: <Widget>[
                          Icon(
                            Icons.book_online,
                            color: Colors.white,
                            size: 12,
                          ),
                          SizedBox(
                            width: 3,
                          ),
                          Text(
                            'Booking Attachment',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    getInternalRemarksWidget(),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton(
                      style: LisStyles.selectButtonStyle,
                      onPressed: () {
                        smartSelect();
                      },
                      child: const Row(
                        children: <Widget>[
                          Icon(
                            Icons.select_all,
                            color: Colors.white,
                            size: 12,
                          ),
                          SizedBox(
                            width: 3,
                          ),
                          Text(
                            'Smart Select',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Visibility(
                      visible: SharedPreferenceData().getRoleCode() ==
                              LisConstants.doctor ||
                          SharedPreferenceData().getRoleCode() ==
                              LisConstants.admin,
                      child: ElevatedButton.icon(
                        style: LisStyles.cancelButtonStyle,
                        onPressed: () {
                          List<PlutoRow> rows = stateManager!.checkedRows;

                          if (rows.isEmpty) {
                            Commonfunctions.instance.showDialogOk(
                                context, "Please select test(s) to reject");
                            return;
                          }
                          if (isResultSavedOrAuthorized()) {
                            Commonfunctions.instance.showDialogOk(context,
                                "Selected test is already authorized or saved, you can't reject authorized or saved test.");
                          } else if (isMoreThan48Hours(rows)) {
                            Commonfunctions.instance.showDialogOk(context,
                                "You can't reject test after 48 hours of sample receive");
                          } else if (isResultSavedForProfile()) {
                            Commonfunctions.instance.showDialogOk(context,
                                "Selected profile test already saved, you can't reject");
                          } else {
                            getRejectPopupView();
                          }
                        },
                        icon: const Icon(
                          Icons.health_and_safety,
                          color: LisColor.colorWhite,
                          size: 16,
                        ), // Add your desired icon here
                        label: const Text(
                          "Doctor Remark",
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton.icon(
                      style: LisStyles.submitButtonStyle,
                      onPressed: () {
                        if (stateManager!.checkedRows.length ==
                            stateManager!.rows.length) {
                          Commonfunctions.instance.confirmationDialogYesNo(
                              context,
                              "Are you sure to save all the test results?", () {
                            saveResultData();
                          }, () {});
                        } else {
                          saveResultData();
                        }
                      },
                      icon: const Icon(
                        Icons.save,
                        color: LisColor.colorWhite,
                        size: 16,
                      ), // Add your desired icon here
                      label: const Text(
                        "Save",
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Visibility(
                      visible: SharedPreferenceData().getRoleCode() ==
                              LisConstants.admin ||
                          SharedPreferenceData().getRoleCode() ==
                              LisConstants.doctor,
                      child: ElevatedButton.icon(
                        style: LisStyles.submitButtonStyleGreen,
                        onPressed: () {
                          if (stateManager!.checkedRows.length ==
                              stateManager!.rows.length) {
                            Commonfunctions.instance.confirmationDialogYesNo(
                                context,
                                "Are you sure to authenticate all the test results?",
                                () {
                              authorizeResultData();
                            }, () {});
                          } else {
                            authorizeResultData();
                          }
                        },
                        icon: const Icon(
                          Icons.task_alt,
                          color: LisColor.colorWhite,
                          size: 16,
                        ), // Add your desired icon here
                        label: const Text(
                          "Authenticate",
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(
                  color: Colors.white10,
                ),
                loadTestResults()
              ],
            ),
          );
        },
      ),
    );
  }

  void _showImagePopup(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Stack(
            children: [
              Center(
                child: url.endsWith('.pdf')
                    ? SfPdfViewer.network(url)
                    : Image.network(
                        url,
                        fit: BoxFit.contain,
                        height: MediaQuery.of(context).size.height,
                        loadingBuilder: (BuildContext context, Widget child,
                            ImageChunkEvent? loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (BuildContext context, Object error,
                            StackTrace? stackTrace) {
                          return Center(
                            child:
                                Text('Failed to load image: \n \n URL: $url'),
                          );
                        },
                      ),
              ),
              Positioned(
                right: 8.0,
                top: 8.0,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: const Icon(
                    Icons.close,
                    color: LisColor.colorRed,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void openInNewTab(String url) async {
    if (await canLaunch(url)) {
      await launch(
        url,
        webOnlyWindowName:
            '_blank', // This ensures it opens in a new tab in web
      );
    } else {
      throw 'Could not launch $url';
    }
  }

  bool isBookingMoreThan48HoursAgo(int bookingDate) {
    // Get the current timestamp
    int currentTime = DateTime.now().millisecondsSinceEpoch;

    // Calculate the difference in milliseconds between the current time and the booking date
    int difference = currentTime - bookingDate;

    // Convert milliseconds to hours (1 hour = 3600000 milliseconds)
    double differenceInHours = difference / (1000 * 60 * 60);

    // Check if the difference is more than 48 hours
    return differenceInHours > 48;
  }

  bool isMoreThan48Hours(List<PlutoRow> rows) {
    bool before48Hours = false;

    for (PlutoRow pr in rows) {
      TestAndResult tar = pr.cells["id"]!.value;
      //TestResult result = tar.result!; //Commented by ali on 2nd Jan 2025
      PatientTest patientTest = tar.test!;
      before48Hours = isBookingMoreThan48HoursAgo(patientTest.createdAt!);
    }
    return before48Hours;
  }

  bool isResultSavedOrAuthorized() {
    bool isResutSaved = false;
    List<PlutoRow> rows = stateManager!.checkedRows;

    for (PlutoRow pr in rows) {
      TestAndResult tar = pr.cells["id"]!.value;
      TestResult result = tar.result!;
      if (result.isSavedOnCrm() || result.approvedByDoctor == true) {
        isResutSaved = true;
      }
    }
    return isResutSaved;
  }

  //New logic of written by Ali on 1st October 2025
  bool isResultSavedForProfile() {
    bool isAnyProfileResultSaved = false;
    List<PlutoRow> checkedRows = stateManager!.checkedRows;
    List<PlutoRow> allRows = stateManager!.rows;

    outerLoop:
    for (PlutoRow prChecked in checkedRows) {
      TestAndResult tar = prChecked.cells["id"]!.value;
      var profileId = tar.test!.crmProfileId;

      for (PlutoRow prAll in allRows) {
        TestAndResult tar = prAll.cells["id"]!.value;
        TestResult result = tar.result!;
        if (tar.test!.crmProfileId == profileId &&
            ((result.analyserValue != null &&
                    result.analyserValue.toString().isNotEmpty) ||
                ((result.analyserValue == null ||
                        result.analyserValue.toString().isEmpty) &&
                    result.isSavedOnCrm()))) {
          isAnyProfileResultSaved = true;
          break outerLoop; // Exit both loops
        }
      }
    }
    return isAnyProfileResultSaved;
  }

  // Old login for profile validation
  // bool isResultSavedForProfile() {
  //   bool isAnyProfileResultSaved = false;
  //   List<PlutoRow> checkedRows = stateManager!.checkedRows;
  //   List<PlutoRow> allRows = stateManager!.rows;

  //   outerLoop:
  //   for (PlutoRow prChecked in checkedRows) {
  //     TestAndResult tar = prChecked.cells["id"]!.value;
  //     var profileId = tar.test!.crmProfileId;

  //     for (PlutoRow prAll in allRows) {
  //       TestAndResult tar = prAll.cells["id"]!.value;
  //       TestResult result = tar.result!;
  //       if (tar.test!.crmProfileId == profileId &&
  //           result.analyserValue != null &&
  //           result.analyserValue.toString().isNotEmpty) {
  //         isAnyProfileResultSaved = true;
  //         break outerLoop; // Exit both loops
  //       } else if (result.isSavedOnCrm()) {
  //         isAnyProfileResultSaved = true;
  //         break outerLoop;
  //       }
  //     }
  //   }
  //   return isAnyProfileResultSaved;
  // }

  Widget getInternalRemarksWidget() {
    if (widget.patient.importantRemark != null &&
        widget.patient.importantRemark! == true) {
      return BlinkingWidget(
        child: ElevatedButton(
          style: LisStyles.cancelButtonStyle,
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => FractionallySizedBox(
                widthFactor: .4,
                child: Dialog(
                  child: ImportentRemarkScreen(
                    bookingTestId: widget.patient.bookingId.toString(),
                  ),
                ),
              ),
            ).then((value) => setState(() {}));
          },
          child: const Row(
            children: <Widget>[
              Icon(
                Icons.edit,
                color: Colors.white,
                size: 12,
              ),
              SizedBox(
                width: 3,
              ),
              Text(
                'Internal Remarks',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ],
          ),
        ),
      );
    } else {
      return ElevatedButton(
        style: LisStyles.submitButtonStyle,
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => FractionallySizedBox(
              widthFactor: .4,
              child: Dialog(
                child: ImportentRemarkScreen(
                  bookingTestId: widget.patient.bookingId.toString(),
                ),
              ),
            ),
          ).then((value) => setState(() {}));
        },
        child: const Row(
          children: <Widget>[
            Icon(
              Icons.edit,
              color: Colors.white,
              size: 12,
            ),
            SizedBox(
              width: 3,
            ),
            Text(
              'Internal Remarks',
              style: TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      );
    }
  }

  void getRejectPopupView() {
    showDialog(
      context: context,
      builder: (context) => const FractionallySizedBox(
        widthFactor: .4,
        heightFactor: .4,
        child: Dialog(
          child: RejectTestScreen(),
        ),
      ),
    ).then((value) {
      if (value != null && value is String) {
        List<PlutoRow> rows = stateManager!.checkedRows;
        for (PlutoRow pr in rows) {
          TestAndResult tar = pr.cells["id"]!.value;
          TestResult result = tar.result!;
          result.resultValue = value;
        }
        rejectReason = value;
        saveResultData();
      }
    });
  }

  String getReasonCode(String reason) {
    if (reason.isEmpty) {
      return ""; // Return empty if reason is empty
    } else if (reason == "Hemolysed sample") {
      return "1";
    } else if (reason == "Clot sample") {
      return "2";
    } else if (reason == "Lipemic sample") {
      return "3";
    } else if (reason == "Quantity not sufficient") {
      return "4";
    } else if (reason == "Repeat Sample") {
      return "5";
    } else {
      return ""; // Return empty if reason is not recognized
    }
  }

  void sendDataForPreviewPeport() {
    List<PlutoRow> rows = stateManager!.checkedRows;

    if (rows.isEmpty) {
      Commonfunctions.instance.showDialogOk(
          context, "Please select test(s) to send preview report");
      return;
    }

    sendPreviewReportAPI(rows);
  }

  void sendPreviewReportAPI(List<PlutoRow> rows) {
    List<String> testResultId = [];
    bool flag = false;
    for (PlutoRow pr in rows) {
      TestAndResult tar = pr.cells["id"]!.value;
      TestResult result = tar.result!;

      if (result.resultValue == null ||
          result.resultValue!.isEmpty ||
          !result.isSavedOnCrm()) {
        Commonfunctions.instance.showDialogOk(context,
            "Please provide the result in selected test before continuing.");
        flag = true;
        break;
      }

      if (result.approvedByDoctor != null && result.approvedByDoctor!) {
        Commonfunctions.instance.showDialogOk(context,
            "The result has already been authorized; you cannot send a preview of the result, Please select only not authorized result.");
        flag = true;
        break;
      }
    }
    if (!flag) {
      for (PlutoRow pr in rows) {
        testResultId = [];
        TestAndResult tar = pr.cells["id"]!.value;
        TestResult result = tar.result!;

        testResultId.add(result.resultId.toString());

        Commonfunctions.instance.showLoaderDialog(context, "Please Wait...");

        APIManager().getSendResultDataToCRM(testResultId).then((value) {
          Navigator.of(context).pop();
          if (value.statusCode == 1) {
            setState(() {
              result.isSelected = false;
              result.printedBy = "1";
              tar.result = result;
              pr.setChecked(false);
              TestAndResultStore().add(tar);
            });
          } else {
            Commonfunctions.instance
                .showDialogOk(context, value.message.toString());
          }
        }).catchError((error) {
          Navigator.of(context).pop();
        }).onError((error, stackTrace) {
          Navigator.of(context).pop();
        });
      }
    } else {
      for (PlutoRow pr in rows) {
        TestAndResult tar = pr.cells["id"]!.value;
        TestResult result = tar.result!;
        setState(() {
          result.isSelected = false;
          tar.result = result;
          pr.setChecked(false);
          TestAndResultStore().add(tar);
        });
      }
    }
  }

  void authorizeResultData() {
    List<PlutoRow> rows = stateManager!.checkedRows;

    if (rows.isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select test(s) to authenticate");
      return;
    }

    _showDialog(context, rows);
  }

  void _showDialog(BuildContext context, List<PlutoRow> rows) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: const Text('Please choose report type'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(color: LisColor.colorRed),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                authorizeTestResultAPI(rows, 0);
              },
              child: const Text('FINAL',
                  style: TextStyle(color: LisColor.successColor)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                authorizeTestResultAPI(rows, 1);
              },
              child: const Text('PROVISIONAL',
                  style: TextStyle(color: LisColor.infoColor)),
            ),
          ],
        );
      },
    );
  }

  void authorizeTestResultAPI(List<PlutoRow> rows, int resultType) {
    bool isFinalAuth = false;
    for (PlutoRow pr in rows) {
      TestAndResult tar = pr.cells["id"]!.value;
      TestResult result = tar.result!;

      if (isFinalAuth) {
        break;
      }

      if ((result.resultValue == null || result.resultValue!.isEmpty) &&
          (result.resultValueHtml == null || result.resultValueHtml!.isEmpty)) {
        continue;
      }

      if (!result.isSavedOnCrm()) {
        continue;
      }

      // if (result.approvedByDoctor != null && result.approvedByDoctor!) {
      //   continue;
      // }

      if (result.approvedByDoctor != null &&
          result.approvedByDoctor! &&
          result.publishedBy == "0") {
        continue;
      }

      Commonfunctions.instance.showLoaderDialog(context, "Please Wait...");

      //Future.delayed(const Duration(seconds: 2));

      APIManager()
          .authorizeTestResult(result.resultId!, resultType)
          .then((value) {
        Navigator.of(context).pop();
        if (value.statusCode == 1) {
          setState(() {
            result.approvedByDoctor = true;
            result.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
            result.isSelected = false;
            tar.result = result;
            pr.setChecked(false);
            TestAndResultStore().add(tar);
          });
        } else if (value.statusCode == -5 && !isFinalAuth) {
          isFinalAuth = true;
          Commonfunctions.instance
              .showDialogOk(context, value.message.toString());
        } else {
          Commonfunctions.instance
              .showDialogOk(context, value.message.toString());
        }
      }).catchError((error) {
        Navigator.of(context).pop();
      }).onError((error, stackTrace) {
        Navigator.of(context).pop();
      });
    }
  }

  void saveResultDataForCytoHistRefresh(TestAndResult testAndResult) {
    final SaveTestResultRequest request = Commonfunctions.instance
        .getSaveTestResultRequest(widget.patient.bookingId!,
            testAndResult.result!, getReasonCode(rejectReason));
    // Commonfunctions.instance.showLoaderDialog(context, "Please Wait...");
    APIManager().saveTestResult(request).then((value) {
      // Navigator.of(context).pop();
      if (value.statusCode == 1) {
        setState(() {
          testAndResult.result!.resultModifyDate =
              DateTime.now().millisecondsSinceEpoch;
          testAndResult.result!.savedAt = DateTime.now().millisecondsSinceEpoch;
          testAndResult.isCytoHistoFilled = true;
          //result.resultId = value.lisPatientResultId;
          // testAndResult.result = testAndResult.result;
          //tar.result = result;
          //pr.setChecked(false);
          TestAndResultStore().add(testAndResult);
        });
      } else {
        Commonfunctions.instance
            .showDialogOk(context, value.message.toString());
      }
    }).catchError((error) {
      //Navigator.of(context).pop();
      Commonfunctions.instance.showDialogOk(context, error.toString());
    }).onError((error, stackTrace) {
      //Navigator.of(context).pop();
      Commonfunctions.instance.showDialogOk(context, error.toString());
    });
  }

  // void saveResultData() {
  //   List<PlutoRow> rows = stateManager!.checkedRows;

  //   if (rows.isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please select test(s) to save");
  //     return;
  //   }

  //   for (PlutoRow pr in rows) {
  //     TestAndResult tar = pr.cells["id"]!.value;
  //     TestResult result = tar.result!;

  //     if (result.isSavedOnCrm()) {
  //       continue;
  //     }

  //     if (result.crmTestId != "-1" &&
  //         (result.resultValue == null || result.resultValue!.isEmpty) &&
  //         result.isBlankAuthenticate) {
  //       result.resultValue = "Not Required";
  //     }

  //     if ((result.resultValue == null || result.resultValue!.isEmpty) &&
  //         (result.resultValueHtml == null || result.resultValueHtml!.isEmpty)) {
  //       continue;
  //     }

  //       // ✅ Show loader once before all API calls
  //   Commonfunctions.instance.showLoaderDialog(context, "Please wait...");

  //     final SaveTestResultRequest request = Commonfunctions.instance
  //         .getSaveTestResultRequest(
  //             widget.patient.bookingId!, result, getReasonCode(rejectReason));
  //     Commonfunctions.instance.showLoaderDialog(context, "Please Wait...");
  //     APIManager().saveTestResult(request).then((value) {
  //       Navigator.of(context).pop();
  //       if (value.statusCode == 1) {
  //         setState(() {
  //           result.resultId = value.lisPatientResultId;
  //           result.setSavedOnCrm(true);
  //           result.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
  //           result.isSelected = false;
  //           tar.result = result;
  //           pr.setChecked(false);
  //           TestAndResultStore().add(tar);
  //         });
  //       } else {
  //         Commonfunctions.instance
  //             .showDialogOk(context, value.message.toString());
  //       }
  //     }).catchError((error) {
  //       Navigator.of(context).pop();
  //       Commonfunctions.instance.showDialogOk(context, error.toString());
  //     }).onError((error, stackTrace) {
  //       Navigator.of(context).pop();
  //       Commonfunctions.instance.showDialogOk(context, error.toString());
  //     });
  //   }
  // }

  void saveResultData() async {
    List<PlutoRow> rows = stateManager!.checkedRows;

    if (rows.isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select test(s) to save");
      return;
    }

    List<Future<void>> saveFutures = [];

    for (PlutoRow pr in rows) {
      TestAndResult tar = pr.cells["id"]!.value;
      TestResult result = tar.result!;

      if (result.isSavedOnCrm()) continue;

      if (result.crmTestId != "-1" &&
          (result.resultValue == null || result.resultValue!.isEmpty) &&
          result.isBlankAuthenticate) {
        result.resultValue = "Not Required";
      }

      if ((result.resultValue == null || result.resultValue!.isEmpty) &&
          (result.resultValueHtml == null || result.resultValueHtml!.isEmpty)) {
        continue;
      }

      final SaveTestResultRequest request = Commonfunctions.instance
          .getSaveTestResultRequest(
              widget.patient.bookingId!, result, getReasonCode(rejectReason));

      //Future.delayed(const Duration(seconds: 2));

      saveFutures.add(_saveSingleResult(request, pr, result, tar));
    }

    if (saveFutures.isEmpty) return;

    // ✅ Show loader once before all API calls
    Commonfunctions.instance.showLoaderDialog(context, "Please wait...");

    try {
      // ✅ Wait for all saves to complete
      await Future.wait(saveFutures);
    } finally {
      // ✅ Dismiss loader only once after everything
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Future<void> _saveSingleResult(
    SaveTestResultRequest request,
    PlutoRow pr,
    TestResult result,
    TestAndResult tar,
  ) async {
    try {
      final value = await APIManager().saveTestResult(request);

      if (value.statusCode == 1) {
        setState(() {
          result.resultId = value.lisPatientResultId;
          result.setSavedOnCrm(true);
          result.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
          result.isSelected = false;
          tar.result = result;
          pr.setChecked(false);
          TestAndResultStore().add(tar);
        });
      } else {
        Commonfunctions.instance
            .showDialogOk(context, value.message.toString());
      }
    } catch (error) {
      Commonfunctions.instance.showDialogOk(context, error.toString());
    }
  }

  void smartSelect() {
    var isSelected = false;

    for (PlutoRow pc in stateManager!.rows) {
      TestAndResult tar = pc.cells["id"]!.value;
      if (tar.result != null &&
          (tar.result!.resultValue != null ||
              tar.result!.resultValueHtml != null) &&
          (tar.result!.resultValue!.isNotEmpty ||
              tar.result!.resultValueHtml!.isNotEmpty) &&
          !tar.result!.isSavedOnCrm()) {
        tar.result!.isSelected = true;
        TestAndResultStore().add(tar);
        pc.setChecked(true);
        isSelected = true;
      }
    }

    if (!isSelected) {
      for (PlutoRow pc in stateManager!.rows) {
        TestAndResult tar = pc.cells["id"]!.value;
        if (tar.result != null &&
            (tar.result!.resultValue != null ||
                tar.result!.resultValueHtml != null) &&
            (tar.result!.resultValue!.isNotEmpty ||
                tar.result!.resultValueHtml!.isNotEmpty) &&
            tar.result!.approvedByDoctor != null &&
            tar.result!.approvedByDoctor == false) {
          tar.result!.isSelected = true;
          TestAndResultStore().add(tar);
          pc.setChecked(true);
          isSelected = true;
        }
      }
    }
  }

  List<PlutoColumn> getColumns() {
    List<PlutoColumn> columns = [];

    columns.add(getPlutoColumn(
        "S. No.", "sno", PlutoColumnType.number(negative: false, format: "#"),
        columnWidth: 80, checkbox: true));

    columns.add(getStatusPlutoColumn("Status", "status", PlutoColumnType.text(),
        columnWidth: 100));

    columns.add(getPlutoColumn("Test Name", "test", PlutoColumnType.text(),
        columnWidth: 250));

    columns.add(getResultPlutoColumn(
        "Result Value", "result", PlutoColumnType.text(),
        columnWidth: 250));

    columns.add(getResultFlagPlutoColumn(
        "Flag", "result-flag", PlutoColumnType.text(),
        columnWidth: 80));

    columns.add(getPlutoColumn(
        "Analyser Result", "analyser-result", PlutoColumnType.text(),
        columnWidth: 150));

    columns.add(getPlutoColumn("Unit", "unit", PlutoColumnType.text(),
        columnWidth: 80));
    columns.add(getPlutoColumn("Analyser", "analyser", PlutoColumnType.text(),
        columnWidth: 120));

    // columns.add(getPlutoColumn("Technique", "technique", PlutoColumnType.text(),
    //     columnWidth: 120));

    columns.add(getPlutoColumn("Display", "display", PlutoColumnType.text(),
        columnWidth: 120));

    columns.add(getAdvicePlutoColumn("Advise", "advise", PlutoColumnType.text(),
        columnWidth: 80));

    columns.add(getPlutoColumn("Barcode", "barcode", PlutoColumnType.text(),
        columnWidth: 120));

    columns.add(getViewAuditPlutoColumn(
        "Audit", "audit", PlutoColumnType.text(),
        columnWidth: 100));

    if (SharedPreferenceData().getUserType() != 1) {
      columns.add(getViewAttachmentPlutoColumn(
          "View TRF", "trf-attachment", PlutoColumnType.text(),
          columnWidth: 150));
    }

    columns.add(PlutoColumn(
        title: "",
        field: "id",
        type: PlutoColumnType.text(),
        hide: true,
        enableEditingMode: false,
        readOnly: true,
        width: 0));

    return columns;
  }

  PlutoColumn getPlutoColumn(String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth,
      bool checkbox = false}) {
    return PlutoColumn(
        title: title,
        field: field,
        type: type,
        enableEditingMode: false,
        readOnly: true,
        width: columnWidth,
        enableRowChecked: checkbox);
  }

  PlutoColumn getResultFlagPlutoColumn(
      String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: false,
      readOnly: true,
      width: columnWidth,
      renderer: (rendererContext) {
        TestAndResult tar = rendererContext.row.cells["id"]!.value;

        return Visibility(
          visible: tar.result!.resultFlag != 0,
          child: BlinkingWidget(
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: tar.result!.color,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  PlutoColumn getResultPlutoColumn(
      String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: true,
      readOnly: false,
      width: columnWidth,
      renderer: (rendererContext) {
        TestAndResult testAndResult = rendererContext.row.cells["id"]!.value;
        // rendererContext.row.setChecked(testAndResult.result!.isSelected);
        return getInputResultCellWidget(testAndResult);
      },
    );
  }

  bool isNumeric(String input) {
    final regex = RegExp(r'^\d*\.?\d*$');
    return regex.hasMatch(input);
  }

  Widget getInputResultCellWidget(TestAndResult testAndResult) {
    var resultType = testAndResult.result!.resultType;
    TestHelpValue? displayHelp;
    List<TestHelpValue> helpValuesList = [];

    if (resultType != null && resultType.toLowerCase().contains("text")) {
      MasterTest masterTest =
          MasterTestStore().findByCrmTestId(testAndResult.test!.testId!);

      if (masterTest.crmTestId != "-1") {
        helpValuesList = masterTest.testHelpValue!;
      }

      displayHelp = helpValuesList.firstWhere(
          (element) => element.isReferenceValue == true,
          orElse: () =>
              TestHelpValue(helpValue: testAndResult.result!.resultValue));

      displayHelp.isReferenceValue ??= false;

      if (displayHelp.isReferenceValue!) {
        testAndResult.result!.displayReading = displayHelp.helpValue;
        TestAndResultStore().add(testAndResult);
      }
    }

    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            ResultsUtility.fixNullString(testAndResult.result!.resultValue,
                def: (testAndResult.result!.resultValueHtml != null &&
                        testAndResult.result!.resultValueHtml!.isNotEmpty)
                    ? "Reported"
                    : ""),
            style: const TextStyle(fontSize: 11, color: Colors.white),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Visibility(
              visible: testAndResult.resultBoxType != null &&
                  testAndResult.resultBoxType.toString().isNotEmpty,
              child: IconButton(
                onPressed: () {
                  showCytoHistoPopupView(testAndResult);
                },
                icon: Icon(
                  Icons.ac_unit_rounded,
                  color: (testAndResult.isCytoHistoFilled ?? false)
                      ? LisColor.successColor
                      : LisColor.warningColor,
                  size: 20,
                ),
              ),
            ),
            Visibility(
              visible: !getIsReadOnly(testAndResult),
              child: IconButton(
                onPressed: () {
                  if (testAndResult.resultBoxType != null &&
                      testAndResult.resultBoxType.toString().isNotEmpty &&
                      !testAndResult.isCytoHistoFilled!) {
                    Commonfunctions.instance.showDialogOk(context,
                        "Please fill in the cyto-histo details before proceeding. This information is necessary to continue.");
                  } else {
                    if (resultType == null ||
                        resultType.toLowerCase().contains("num")) {
                      prompt(
                        context,
                        initialValue: testAndResult.result!.resultValue,
                        title: Text(
                            "Result Input For ${testAndResult.test!.testName!}"),
                        validator: (p0) {
                          if (p0 != null &&
                              resultType != null &&
                              resultType.toLowerCase().contains("num")) {
                            if (!isNumeric(p0)) {
                              return "Please enter only numeric value";
                            }
                          }
                          return null;
                        },
                      ).then((value) {
                        testAndResult.result!.resultValue = value;
                        // testAndResult.result!.isSelected = true;
                        testAndResult.result!.setSavedOnCrm(false);
                        TestAndResultStore().add(testAndResult);
                      });
                    } else if (resultType.toLowerCase().contains("text")) {
                      showDialog(
                          context: context,
                          builder: (context) => FractionallySizedBox(
                                heightFactor: .5,
                                widthFactor: .4,
                                child: Dialog(
                                  child: HelpValueListScreen(
                                    helpValues: helpValuesList,
                                    title: testAndResult.result!.testName!,
                                  ),
                                ),
                              )).then((value) {
                        if (value == null) {
                          return;
                        }

                        testAndResult.result!.resultValue = value;

                        // if (testAndResult.result!.resultValue != null &&
                        //     testAndResult.result!.resultValue!.isNotEmpty) {
                        //   testAndResult.result!.isSelected = true;
                        // } else {
                        //   testAndResult.result!.isSelected = false;
                        // }

                        testAndResult.result!.setSavedOnCrm(false);
                        testAndResult.result!.approvedByDoctor = false;
                        testAndResult.result!.resultModifyDate =
                            DateTime.now().millisecondsSinceEpoch;

                        var selectedValue = helpValuesList.firstWhere(
                            (element) =>
                                element.helpValue!.toLowerCase() ==
                                testAndResult.result!.resultValue!
                                    .toLowerCase(),
                            orElse: () => TestHelpValue(
                                helpValue: testAndResult.result!.resultValue));

                        selectedValue.isAbnormal ??= false;

                        if (selectedValue.isAbnormal!) {
                          testAndResult.result!.color = const Color(0xffB03A2E);
                          testAndResult.result!.resultStatus = "Abnormal";
                          testAndResult.result!.isAbnormal = true;
                        } else {
                          testAndResult.result!.color = null;
                          testAndResult.result!.resultStatus = "Normal";
                          testAndResult.result!.isAbnormal = false;
                        }

                        // if (testAndResult.cultureStatus == 333) {
                        //   _cultureStatus = 333;
                        //   if (value.toLowerCase() == "negative") {
                        //     setState(() {
                        //       _cultureFilter = "Negative";
                        //     });
                        //   } else if (value.toLowerCase() == "positive") {
                        //     setState(() {
                        //       _cultureFilter = "Positive";
                        //     });
                        //   } else if (value.toLowerCase() == "na") {
                        //     setState(() {
                        //       _cultureFilter = "NA";
                        //     });
                        //   }
                        //   _applyCultureFilter();
                        // }

                        // if (testAndResult.cultureStatus == 333) {
                        //   _cultureStatus = 333;

                        //   final crmProfileId =
                        //       testAndResult.test!.crmProfileId!;

                        //   setState(() {
                        //     if (value.toLowerCase() == "negative") {
                        //       _cultureFilters[crmProfileId] = "Negative";
                        //     } else if (value.toLowerCase() == "positive") {
                        //       _cultureFilters[crmProfileId] = "Positive";
                        //     } else if (value.toLowerCase() == "na") {
                        //       _cultureFilters[crmProfileId] = "NA";
                        //     }
                        //   });

                        //   _applyCultureFilter(
                        //       crmProfileId); // only filter that group
                        // }

                        final crmId = testAndResult.test!.crmProfileId ?? '';
                        final sel = (value ?? '').toString().toLowerCase();

// update per-group filter map
                        //setState(() {
                        if (sel == 'negative') {
                          _cultureFilters[crmId] = 'Negative';
                        } else if (sel == 'positive') {
                          _cultureFilters[crmId] = 'Positive';
                        } else {
                          _cultureFilters[crmId] = 'NA';
                        }
                        // });

// persist selection to hive (you already do this)
                        TestAndResultStore().add(testAndResult);

// refresh grid rows
                        _applyCultureFilter();

                        //TestAndResultStore().add(testAndResult);
                      });
                    } else if (testAndResult.result!.resultType!
                        .toLowerCase()
                        .contains("comment")) {
                      showDialog(
                          context: context,
                          builder: (context) => Dialog(
                                child: CommentResultSelectionScreen(
                                  testResult: testAndResult.result!,
                                ),
                              )).then((value) {
                        if (value == null) {
                          return;
                        }
                        testAndResult.result = value;

                        // if (testAndResult.result!.resultValue != null &&
                        //     testAndResult.result!.resultValue!.isNotEmpty) {
                        //   testAndResult.result!.isSelected = true;
                        // } else {
                        //   testAndResult.result!.isSelected = false;
                        // }

                        testAndResult.result!.setSavedOnCrm(false);
                        testAndResult.result!.approvedByDoctor = false;
                        testAndResult.result!.resultModifyDate =
                            DateTime.now().millisecondsSinceEpoch;
                        TestAndResultStore().add(testAndResult);
                      });
                    }
                  }
                },
                icon: const Icon(
                  Icons.edit_note,
                  color: Colors.green,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void showCytoHistoPopupView(TestAndResult testAndResult) {
    showDialog(
      context: context,
      builder: (context) => FractionallySizedBox(
        widthFactor: .3,
        heightFactor: testAndResult.resultBoxType.toString() == "1" ? .6 : .4,
        child: Dialog(
          child: CytoHistoDetailScreen(testAndResult: testAndResult),
        ),
      ),
    ).then((value) {
      if (value == 1) {
        saveResultDataForCytoHistRefresh(testAndResult);
      }
    });
  }

  PlutoColumn getViewAttachmentPlutoColumn(
      String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: false,
      readOnly: true,
      width: columnWidth,
      renderer: (rendererContext) {
        TestAndResult testAndResult = rendererContext.row.cells["id"]!.value;

        testAndResult.result!.crmTestId ??= testAndResult.test!.testId;
        return Visibility(
          visible: testAndResult.test!.analyserName != null &&
              testAndResult.test!.analyserName.toString().isNotEmpty,
          child: ElevatedButton(
              onPressed: () {
                if (testAndResult.test!.analyserName != null &&
                    testAndResult.test!.analyserName.toString().isNotEmpty) {
                  if (kIsWeb) {
                    openInNewTab(testAndResult.test!.analyserName.toString());
                  } else {
                    _showImagePopup(
                        context, testAndResult.test!.analyserName.toString());
                  }
                }
                // const String imageUrl =
                //     'https://fastly.picsum.photos/id/28/4928/3264.jpg?hmac=GnYF-RnBUg44PFfU5pcw_Qs0ReOyStdnZ8MtQWJqTfA';

                // const String imageUrl =
                //     "https://cdn.syncfusion.com/content/PDFViewer/flutter-succinctly.pdf";
              },
              child: const Text("View TRF")),
        );
      },
    );
  }

  PlutoColumn getViewAuditPlutoColumn(
      String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: false,
      readOnly: true,
      width: columnWidth,
      renderer: (rendererContext) {
        TestAndResult testAndResult = rendererContext.row.cells["id"]!.value;
        testAndResult.result!.crmTestId ??= testAndResult.test!.testId;
        return ElevatedButton(
            onPressed: () {
              testAndResult.result!.crmTestId ??= testAndResult.test!.testId;
              showDialog(
                context: context,
                builder: (context) => FractionallySizedBox(
                    widthFactor: .4,
                    child: Dialog(
                      child: TestAuditReportScreen(
                        testId: testAndResult.result!.testInfoId,
                        testName: testAndResult.result!.testName!,
                      ),
                    )),
              ).then((value) => setState(() {}));
            },
            child: const Text("Audit"));
      },
    );
  }

  PlutoColumn getAdvicePlutoColumn(
      String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: false,
      readOnly: true,
      width: columnWidth,
      renderer: (rendererContext) {
        TestAndResult testAndResult = rendererContext.row.cells["id"]!.value;
        testAndResult.result!.crmTestId ??= testAndResult.test!.testId;
        return IconButton(
          onPressed: () {
            testAndResult.result!.crmTestId ??= testAndResult.test!.testId;
            showDialog(
                context: context,
                builder: (context) => Dialog(
                      child: GenericCommentResultSelectionScreen(
                        testResult: testAndResult.result,
                      ),
                    )).then((value) {
              if (value != null) {
                testAndResult.result = value;
                TestAndResultStore().add(testAndResult);
              }
            });
          },
          icon: Icon(
            Icons.comment,
            color: (testAndResult.result!.comments == null ||
                    testAndResult.result!.comments!.isEmpty)
                ? Colors.white60
                : Colors.amber,
            size: 16,
          ),
        );
      },
    );
  }

  PlutoColumn getStatusPlutoColumn(
      String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: false,
      readOnly: true,
      width: columnWidth,
      renderer: (rendererContext) {
        TestAndResult testAndResult = rendererContext.row.cells["id"]!.value;

        var saved = testAndResult.result!.isSavedOnCrm();
        var authorised = testAndResult.result!.approvedByDoctor ?? false;

        return Row(
          children: [
            Visibility(
              visible: saved,
              child: const Icon(
                Icons.save,
                size: 18,
                color: LisColor.infoColor,
              ),
            ),
            const SizedBox(
              width: 6,
            ),
            Visibility(
              visible:
                  checkPrintedBy(testAndResult.result!.printedBy.toString()),
              child: const Icon(
                Icons.preview,
                size: 18,
                color: Color.fromARGB(255, 0, 191, 171),
              ),
            ),
            const SizedBox(
              width: 6,
            ),
            Visibility(
              visible: authorised,
              child: Icon(
                Icons.task_alt,
                size: 18,
                color: getIsReadOnly(testAndResult)
                    ? LisColor.successColor
                    : LisColor.warningColor,
              ),
            ),
          ],
        );
      },
    );
  }

  bool checkPrintedBy(String printedBy) {
    // if (printedBy == null || printedBy.isEmpty) {
    //   return false; // Return false if printedBy is null or empty
    // }

    if (printedBy == "1") {
      return true; // Return true if printedBy is "1"
    } else {
      return false; // Return false for any other string
    }
  }

  PlutoCell getCell(
    dynamic value,
  ) {
    return PlutoCell(value: value);
  }

  Map<String, PlutoCell> getCellsForRow(int sno, TestAndResult testAndResult) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    cells.putIfAbsent("sno", () => getCell(sno));

    cells.putIfAbsent(
        "status",
        () => getCell({
              "saved": testAndResult.result!.isSavedOnCrm(),
              "authorised": testAndResult.result!.isAuthorized,
              "previewReport": testAndResult.result!.printedBy
            }));
    cells.putIfAbsent(
        "test",
        () => getCell(
            ResultsUtility.fixNullString(testAndResult.test!.testName)));
    cells.putIfAbsent(
        "result",
        () => getCell(
            ResultsUtility.fixNullString(testAndResult.result!.resultValue)));
    cells.putIfAbsent(
        "result-flag",
        () => getCell(ResultsUtility.fixNullString(
            testAndResult.result!.resultFlag.toString())));
    cells.putIfAbsent(
        "analyser-result",
        () => getCell(
            ResultsUtility.fixNullString(testAndResult.result!.analyserValue)));
    cells.putIfAbsent(
        "unit",
        () => getCell(
            ResultsUtility.fixNullString(testAndResult.result!.resultUnit)));
    cells.putIfAbsent(
        "analyser",
        () => getCell(
            ResultsUtility.fixNullString(testAndResult.result!.analyserName)));
    // cells.putIfAbsent(
    //     "technique",
    //     () => getCell(
    //         ResultsUtility.fixNullString(testAndResult.result!.technique)));
    cells.putIfAbsent(
        "display",
        () => getCell(ResultsUtility.fixNullString(
            testAndResult.result!.displayReading)));
    cells.putIfAbsent(
        "advise",
        () => getCell(
            ResultsUtility.fixNullString(testAndResult.result!.comments)));
    cells.putIfAbsent(
        "barcode",
        () => getCell(
            ResultsUtility.fixNullString(testAndResult.test!.barCodeId)));
    cells.putIfAbsent("audit", () => getCell("View Audit"));
    if (SharedPreferenceData().getUserType() != 1) {
      cells.putIfAbsent("trf-attachment", () => getCell("View TRF"));
    }
    cells.putIfAbsent("id", () => getCell(testAndResult));
    return cells;
  }

  void _initCultureFiltersFromBox() {
    final box = TestAndResultStore().getBox();
    // Reset map
    //_cultureFilters.clear();

    for (var tr in box.values) {
      try {
        final crm = tr.test?.crmProfileId;
        final val = tr.result?.resultValue?.toString().toLowerCase() ?? '';
        if (crm != null && tr.cultureStatus == 333) {
          if (val == 'negative') {
            _cultureFilters[crm] = 'Negative';
          } else if (val == 'positive') {
            _cultureFilters[crm] = 'Positive';
          } else {
            _cultureFilters[crm] = 'NA';
          }
        }
      } catch (_) {
        // ignore malformed entries
      }
    }
  }

  List<PlutoRow> buildRows(List<TestAndResult> data) {
    List<PlutoRow> rows = [];

    // group by crmProfileId (use empty string if null)
    final Map<String, List<TestAndResult>> grouped = {};
    for (var item in data) {
      final crm = item.test?.crmProfileId ?? '';
      grouped.putIfAbsent(crm, () => []);
      grouped[crm]!.add(item);
    }

    // Collect filtered items
    List<TestAndResult> filteredData = [];

    for (final entry in grouped.entries) {
      final crmId = entry.key;
      final group = entry.value;

      // Determine allowed statuses for this group:
      // default: include only 0 and 333
      final filter = _cultureFilters[crmId]; // may be null
      final Set<int> allowed = {0, 333};

      if (filter != null) {
        if (filter == 'Negative') {
          allowed.add(1);
        } else if (filter == 'Positive') {
          allowed.add(2);
        } // 'NA' means default {0,333}
      }

      // Add only those items in the group that match allowed statuses
      filteredData
          .addAll(group.where((e) => allowed.contains(e.cultureStatus ?? -1)));
    }

    // Sort final flattened list by sequenceNumber
    filteredData.sort((a, b) =>
        (a.test?.sequenceNumber ?? 0).compareTo(b.test?.sequenceNumber ?? 0));

    // Build PlutoRows as before
    int sno = 1;
    for (final testAndResult in filteredData) {
      final tar = testAndResult;
      tar.result ??= buildTestResultForTest(tar.test!);
      final processed =
          performaCalculationsAndCheckDependency(tar, filteredData);
      final validated =
          ResultsUtility.validateTestValueRange(processed, widget.patient);

      if (validated.result != null &&
          validated.result!.approvedByDoctor == true &&
          SharedPreferenceData().getRoleCode() == 3) {
        validated.result!.isReadOnly = true;
      } else if (validated.result != null &&
          validated.result!.publishedBy != null &&
          validated.result!.publishedBy == "0") {
        validated.result!.isReadOnly = true;
      }

      rows.add(PlutoRow(cells: getCellsForRow(sno, validated)));
      sno++;
    }

    return rows;
  }

  // List<PlutoRow> buildRows(List<TestAndResult> data,
  //     [String? filterCrmProfileId]) {
  //   List<TestAndResult> filteredData = [];

  //   // Group by crmProfileId
  //   final Map<String, List<TestAndResult>> grouped = {};
  //   for (var item in data) {
  //     grouped.putIfAbsent(item.test!.crmProfileId!, () => []);
  //     grouped[item.test!.crmProfileId!]!.add(item);
  //   }

  //   for (var entry in grouped.entries) {
  //     final crmId = entry.key;
  //     final group = entry.value;

  //     // If filtering a specific crmProfileId, apply only there
  //     if (filterCrmProfileId != null && crmId == filterCrmProfileId) {
  //       final filter = _cultureFilters[crmId];

  //       if (filter == "NA") {
  //         filteredData.addAll(group
  //             .where((e) => e.cultureStatus == 0 || e.cultureStatus == 333));
  //       } else if (filter == "Negative") {
  //         filteredData.addAll(group.where((e) =>
  //             e.cultureStatus == 0 ||
  //             e.cultureStatus == 333 ||
  //             e.cultureStatus == 1));
  //       } else if (filter == "Positive") {
  //         filteredData.addAll(group.where((e) =>
  //             e.cultureStatus == 0 ||
  //             e.cultureStatus == 333 ||
  //             e.cultureStatus == 2));
  //       } else {
  //         filteredData.addAll(group); // if no filter yet
  //       }
  //     } else {
  //       filteredData.addAll(group); // untouched groups
  //     }
  //   }

  //   // Sort all together
  //   filteredData.sort(
  //     (a, b) => a.test!.sequenceNumber!.compareTo(b.test!.sequenceNumber!),
  //   );

  //   // Build PlutoRows as before
  //   List<PlutoRow> rows = [];
  //   int sno = 1;
  //   for (TestAndResult testAndResult in filteredData) {
  //     testAndResult.result ??= buildTestResultForTest(testAndResult.test!);
  //     testAndResult =
  //         performaCalculationsAndCheckDependency(testAndResult, filteredData);
  //     testAndResult =
  //         ResultsUtility.validateTestValueRange(testAndResult, widget.patient);

  //     if (testAndResult.result != null &&
  //         testAndResult.result!.approvedByDoctor != null &&
  //         testAndResult.result!.approvedByDoctor == true &&
  //         SharedPreferenceData().getRoleCode() == 3) {
  //       testAndResult.result!.isReadOnly = true;
  //     } else if (testAndResult.result != null &&
  //         testAndResult.result!.publishedBy != null &&
  //         testAndResult.result!.publishedBy == "0") {
  //       testAndResult.result!.isReadOnly = true;
  //     }

  //     rows.add(
  //       PlutoRow(
  //         cells: getCellsForRow(sno, testAndResult),
  //       ),
  //     );
  //     sno++;
  //   }

  //   return rows;
  // }

  // List<PlutoRow> buildRows(List<TestAndResult> data) {
  //   List<PlutoRow> rows = [];

  //   List<TestAndResult> filteredData = [];

  //   if (_cultureStatus == 333) {
  //     // 🔑 Use _cultureFilter (NA, Negative, Positive)
  //     if (_cultureFilter == "NA") {
  //       filteredData = data
  //           .where((e) => e.cultureStatus == 0 || e.cultureStatus == 333)
  //           .toList();
  //     } else if (_cultureFilter == "Negative") {
  //       filteredData = data
  //           .where((e) =>
  //               e.cultureStatus == 0 ||
  //               e.cultureStatus == 333 ||
  //               e.cultureStatus == 1)
  //           .toList();
  //     } else if (_cultureFilter == "Positive") {
  //       filteredData = data
  //           .where((e) =>
  //               e.cultureStatus == 0 ||
  //               e.cultureStatus == 333 ||
  //               e.cultureStatus == 2)
  //           .toList();
  //     }
  //     filteredData.sort(
  //       (a, b) => a.test!.sequenceNumber!.compareTo(b.test!.sequenceNumber!),
  //     );

  //     // // ✅ Save filter in Hive so it persists
  //     // Hive.box("settings").put("cultureFilter", _cultureFilter);
  //     // Hive.box("settings").put("cultureStatus", _cultureStatus);

  //     //_applyCultureFilter();
  //   } else {
  //     // filteredData = data;
  //     // filteredData.sort(
  //     //     (a, b) => a.test!.sequenceNumber!.compareTo(b.test!.sequenceNumber!));
  //     filteredData = data
  //       ..sort((a, b) =>
  //           a.test!.sequenceNumber!.compareTo(b.test!.sequenceNumber!));
  //   }

  //   // Sort by sequence number
  //   // filteredData.sort(
  //   //   (a, b) => a.test!.sequenceNumber!.compareTo(b.test!.sequenceNumber!),
  //   // );

  //   int sno = 1;
  //   for (TestAndResult testAndResult in filteredData) {
  //     testAndResult.result ??= buildTestResultForTest(testAndResult.test!);
  //     testAndResult =
  //         performaCalculationsAndCheckDependency(testAndResult, filteredData);
  //     testAndResult =
  //         ResultsUtility.validateTestValueRange(testAndResult, widget.patient);

  //     if (testAndResult.result != null &&
  //         testAndResult.result!.approvedByDoctor != null &&
  //         testAndResult.result!.approvedByDoctor == true &&
  //         SharedPreferenceData().getRoleCode() == 3) {
  //       testAndResult.result!.isReadOnly = true;
  //     } else if (testAndResult.result != null &&
  //         testAndResult.result!.publishedBy != null &&
  //         testAndResult.result!.publishedBy == "0") {
  //       testAndResult.result!.isReadOnly = true;
  //     }

  //     rows.add(
  //       PlutoRow(
  //         cells: getCellsForRow(sno, testAndResult),
  //       ),
  //     );
  //     sno++;
  //   }

  //   return rows;
  // }

  // List<PlutoRow> buildRows(List<TestAndResult> data) {
  //   List<PlutoRow> rows = [];

  //   data.sort(
  //       (a, b) => a.test!.sequenceNumber!.compareTo(b.test!.sequenceNumber!));

  //   int sno = 1;
  //   for (TestAndResult testAndResult in data) {
  //     testAndResult.result ??= buildTestResultForTest(testAndResult.test!);
  //     testAndResult =
  //         performaCalculationsAndCheckDependency(testAndResult, data);
  //     testAndResult =
  //         ResultsUtility.validateTestValueRange(testAndResult, widget.patient);

  //     if (testAndResult.result != null &&
  //         testAndResult.result!.approvedByDoctor != null &&
  //         testAndResult.result!.approvedByDoctor == true &&
  //         SharedPreferenceData().getRoleCode() == 3) {
  //       testAndResult.result!.isReadOnly = true;
  //     } else if (testAndResult.result != null &&
  //         testAndResult.result!.publishedBy != null &&
  //         testAndResult.result!.publishedBy == "0") {
  //       testAndResult.result!.isReadOnly = true;
  //     }

  //     rows.add(
  //       PlutoRow(
  //         cells: getCellsForRow(sno, testAndResult),
  //       ),
  //     );
  //     sno = sno + 1;
  //   }

  //   return rows;
  // }

  bool getIsReadOnly(TestAndResult testAndResult) {
    if (testAndResult.result != null &&
        testAndResult.result!.approvedByDoctor != null &&
        testAndResult.result!.approvedByDoctor == true &&
        SharedPreferenceData().getRoleCode() == 3) {
      testAndResult.result!.isReadOnly = true;
      return true;
    } else if (testAndResult.result != null &&
        testAndResult.result!.publishedBy != null &&
        testAndResult.result!.publishedBy == "0") {
      testAndResult.result!.isReadOnly = true;
      return true;
    }
    return false;
  }

  TestAndResult performaCalculationsAndCheckDependency(
      TestAndResult tas, List<TestAndResult> tasList) {
    tas.result!.crmTestId ??= tas.result!.crmTestCode;

    if (tas.result!.crmTestId == null) {
      return tas;
    }

    MasterTest masterTest =
        MasterTestStore().findByCrmTestId(tas.result!.crmTestId!);

    if (masterTest.crmTestId == "-1") {
      return tas;
    }

    if (masterTest.dependentTest != null &&
        masterTest.dependentTest! == true &&
        masterTest.dependentOnTestId != null &&
        masterTest.dependentOnTestId!.isNotEmpty) {
      var testDepId = masterTest.dependentOnTestId;
      var ptDep = tasList.firstWhere(
        (element) => element.test!.testId == testDepId,
        orElse: () => TestAndResult(),
      );

      var testResultDep = ptDep.result;

      if (testResultDep != null &&
          testResultDep.crmTestId != "-1" &&
          (testResultDep.resultValue != null &&
              testResultDep.resultValue!.isNotEmpty) &&
          testResultDep.isAbnormal != null &&
          testResultDep.isAbnormal! == false) {
        tas.result!.resultValue = "Not Required";
        tas.result!.isBlankAuthenticate = true;
        tas.result!.isReadOnly = true;
        return tas;
      } else {
        tas.result!.isReadOnly = false;
      }
    }

    tas.result!.isBlankAuthenticate = masterTest.blankAuthorize ?? false;

    if (tas.result!.resultType == null ||
        tas.result!.resultType!.isEmpty ||
        !tas.result!.resultType!.toLowerCase().contains("num")) {
      return tas;
    }

    if (masterTest.resultFormula != null &&
        masterTest.resultFormula!.isNotEmpty) {
      var formula = masterTest.resultFormula!;
      String pattern = r'[^\w\s]';

      List<String> expFields = formula.split(RegExp(pattern));
      expFields.removeWhere((element) => element.isEmpty);

      for (int i = 0; i < expFields.length; i++) {
        var f = expFields[i];

        if (f.toLowerCase().startsWith("cid")) {
          var cid = f.substring(3);
          var test =
              tasList.firstWhere((element) => element.test!.testId == cid);
          var testResult = test.result;

          if (testResult!.crmTestId != "-1" &&
              testResult.resultValue != null &&
              testResult.resultValue!.isNotEmpty &&
              !testResult.resultValue!.contains(">") &&
              !testResult.resultValue!.contains("<")) {
            formula = formula.replaceAll(f, testResult.resultValue!);
          } else {
            formula = formula.replaceAll(f, "0");
          }
        }
      }

      //formula = expFields.join("");
      double result = evaluateExpression(formula);
      if (result.isNaN || result.isInfinite) {
        result = 0;
      }
      tas.result!.resultValue = result.toStringAsFixed(2);
    }

    return tas;
  }

  double evaluateExpression(String expression) {
    // Create a Parser
    Parser parser = Parser();

    // Parse the expression
    Expression exp = parser.parse(expression);

    // Create a Context
    ContextModel contextModel = ContextModel();

    // Evaluate the expression
    double result = exp.evaluate(EvaluationType.REAL, contextModel);

    return result;
  }

  TestResult buildTestResultForTest(PatientTest pt) {
    var masterTest = MasterTestStore().findByCrmTestId(pt.testId!);

    var testResult = TestResult(pt.testId,
        resultId: const Uuid().v4(),
        testBookingId: widget.patient.bookingId,
        testInfoId: pt.lisTestInformationId,
        barCode: pt.barCodeId,
        department: pt.lisMasterTestDepartmentId,
        testName: pt.testName);
    testResult.crmTestId = pt.testId;
    testResult.resultUnit = masterTest.unit;
    testResult.technique = masterTest.technique;
    testResult.resultType = masterTest.resultType;

    testResult.analyserId = pt.analyserId;
    testResult.analyserTestCode = pt.analyserTestCode;
    // testResult.analyserName = pt.analyserName;
    testResult.approvedByDoctor = false;
    testResult.resultFlag = 0;
    var ageIndays =
        int.parse(ResultsUtility.fixNullString(widget.patient.age)) * 365;
    for (TestValueRange tv in masterTest.testValueRange!) {
      if (tv.ageFromInDays! <= ageIndays && tv.ageToInDays! >= ageIndays) {
        if (widget.patient.gender!.toLowerCase().startsWith("m")) {
          testResult.displayReading = tv.displayRegardingMale!;
          testResult.resultRangeFrom = tv.maleNormalFrom;
          testResult.resultRangeTo = tv.maleNormalTo;
        } else {
          testResult.displayReading = tv.displayRegardingFemale!;
          testResult.resultRangeFrom = tv.femaleNormalFrom;
          testResult.resultRangeTo = tv.femaleNormalTo;
        }

        break;
      }
    }

    testResult.setSavedOnCrm(false);

    return testResult;
  }

  void saveResultsToLocal(BookingDetailsResponse data) async {
    for (TestAndResult testAndResult in data.testAndResultList ??= []) {
      testAndResult.result ??= buildTestResultForTest(testAndResult.test!);
      testAndResult =
          ResultsUtility.validateTestValueRange(testAndResult, widget.patient);
      TestAndResultStore().add(testAndResult);
    }
  }

  // Widget getGrid(BookingDetailsResponse data) {
  //   saveResultsToLocal(data);

  //   return ValueListenableBuilder(
  //     valueListenable: TestAndResultStore().getBox().listenable(),
  //     builder: (context, value, child) {
  //       return PlutoGrid(
  //         mode: PlutoGridMode.readOnly,
  //         columns: getColumns(),
  //         rows: buildRows(TestAndResultStore().getBox().values.toList()),
  //         onLoaded: (PlutoGridOnLoadedEvent event) {
  //           event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
  //           stateManager = event.stateManager;

  //           stateManager!.setShowColumnFilter(true);
  //         },
  //         configuration: const PlutoGridConfiguration.dark(
  //             columnSize: PlutoGridColumnSizeConfig(
  //                 autoSizeMode: PlutoAutoSizeMode.none),
  //             style: PlutoGridStyleConfig.dark(
  //                 checkedColor: LisColor.infoColor,
  //                 borderColor: Colors.white12,
  //                 activatedColor: Color.fromARGB(100, 3, 168, 244),
  //                 enableRowColorAnimation: true,
  //                 cellTextStyle: TextStyle(fontSize: 11, color: Colors.white),
  //                 rowColor: LisColor.backgroundColorDark,
  //                 gridBackgroundColor: LisColor.backgroundColorDark),
  //             scrollbar: PlutoGridScrollbarConfig(
  //                 isAlwaysShown: true,
  //                 scrollbarThickness: 10,
  //                 scrollbarThicknessWhileDragging: 10,
  //                 onlyDraggingThumb: false)),
  //       );
  //     },
  //   );
  // }

  Widget getGrid(BookingDetailsResponse data) {
    saveResultsToLocal(data);

    // initialize filters from Hive **once** after data is saved
    if (!_filtersInitialized) {
      _initCultureFiltersFromBox();
      _filtersInitialized = true;
    }

    final box = TestAndResultStore().getBox();

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, value, child) {
        // ✅ Use _cultureFilter directly
        final rows = buildRows(box.values.toList());

        return PlutoGrid(
          mode: PlutoGridMode.readOnly,
          columns: getColumns(),
          rows: rows,
          onLoaded: (PlutoGridOnLoadedEvent event) {
            event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
            stateManager = event.stateManager;
            stateManager!.setShowColumnFilter(true);
          },
          configuration: const PlutoGridConfiguration.dark(
            columnSize: PlutoGridColumnSizeConfig(
              autoSizeMode: PlutoAutoSizeMode.none,
            ),
            style: PlutoGridStyleConfig.dark(
              checkedColor: LisColor.infoColor,
              borderColor: Colors.white12,
              activatedColor: Color.fromARGB(100, 3, 168, 244),
              enableRowColorAnimation: true,
              cellTextStyle: TextStyle(fontSize: 11, color: Colors.white),
              rowColor: LisColor.backgroundColorDark,
              gridBackgroundColor: LisColor.backgroundColorDark,
            ),
            scrollbar: PlutoGridScrollbarConfig(
              isAlwaysShown: true,
              scrollbarThickness: 10,
              scrollbarThicknessWhileDragging: 10,
              onlyDraggingThumb: false,
            ),
          ),
        );
      },
    );
  }

  // void _applyCultureFilter() {
  //   final data = TestAndResultStore().getBox().values.toList();
  //   final filteredRows = buildRows(data);

  //   if (stateManager != null) {
  //     stateManager!.removeRows(stateManager!.rows);
  //     stateManager!.appendRows(filteredRows);
  //   }
  // }

  // void _applyCultureFilter(String crmProfileId) {
  //   final data = TestAndResultStore().getBox().values.toList();
  //   final filteredRows = buildRows(data, crmProfileId);

  //   if (stateManager != null) {
  //     stateManager!.removeRows(stateManager!.rows);
  //     stateManager!.appendRows(filteredRows);
  //   }
  // }

  void _applyCultureFilter() {
    final data = TestAndResultStore().getBox().values.toList();
    final filteredRows = buildRows(data);

    if (stateManager != null) {
      stateManager!.removeRows(stateManager!.rows);
      stateManager!.appendRows(filteredRows);
    } else {
      // If grid not yet loaded, calling setState will ensure the ValueListenableBuilder rebuilds
      setState(() {});
    }
  }

  Widget loadTestResults() {
    return Expanded(
      child: FutureBuilder(
        future: APIManager().getBookingDetails(widget.patient.bookingId!),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return getGrid(snapshot.data!);
          } else if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          } else {
            return const Center(
              child: SizedBox(
                width: 62,
                height: 62,
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            );
          }
        },
      ),
    );
  }

  List<MasterTestDepartments> getDepartments() {
    var departments =
        MasterTestDepartments.decode(SharedPreferenceData().getDepartment());
    departments.add(MasterTestDepartments(
        masterTestDepartmentId: "-1",
        masterTestDepartmentName: "All My Departments"));

    departments.sort((a, b) => a.masterTestDepartmentName!
        .toLowerCase()
        .compareTo(b.masterTestDepartmentName!.toLowerCase()));

    return departments;
  }

  MasterTestDepartments getDepartmentsById(String departmentId) {
    var departments =
        MasterTestDepartments.decode(SharedPreferenceData().getDepartment());
    return departments.firstWhere(
        (element) => element.masterTestDepartmentId == departmentId);
  }

  Widget getFileAttachmentWidget() {
    return Container(
      decoration: BoxDecoration(
        color: LisColor.backgroundColorLight,
        border: Border.all(
          color: Colors.white70,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Visibility(
            visible: widget.patient.fileExtension != null &&
                widget.patient.fileExtension?.toLowerCase().contains("pdf") ==
                    true,
            child: IconButton(
                onPressed: () {
                  downloadFile();
                },
                icon: const Icon(
                  Icons.picture_as_pdf,
                  color: LisColor.colorWhite,
                  size: 18,
                )),
          ),
          Visibility(
            visible: isImageIconVisible(),
            child: IconButton(
                onPressed: () {
                  downloadFile();
                },
                icon: const Icon(
                  Icons.image,
                  color: LisColor.colorWhite,
                  size: 18,
                )),
          ),
          Visibility(
            visible: widget.patient.fileAttached == null
                ? true
                : !widget.patient.fileAttached!,
            child: IconButton(
              onPressed: () {
                getFileFromSystem();
              },
              icon: const Icon(
                Icons.attach_file_rounded,
                color: LisColor.colorWhite,
                size: 18,
              ),
            ),
          ),
          Visibility(
              visible: isFileAttached(),
              child: IconButton(
                  onPressed: () {
                    Commonfunctions.instance.confirmationDialogYesNo(
                        context, "Are you sure you want remove the attachment?",
                        () {
                      widget.patient.fileAttached = false;
                      widget.patient.fileExtension = null;
                      widget.patient.fileUploaded = false;

                      /// call api to remove the attachment
                      removeAttachmentAPICall();

                      setState(() {});
                    }, null);
                  },
                  icon: const Icon(
                    Icons.close,
                    color: LisColor.colorRed,
                  )))
        ],
      ),
    );
  }

  bool isImageIconVisible() {
    return widget.patient.fileExtension != null &&
        (widget.patient.fileExtension!.toLowerCase().contains("png") ||
            widget.patient.fileExtension!.toLowerCase().contains("jpg") ||
            widget.patient.fileExtension!.toLowerCase().contains("jpeg"));
  }

  removeAttachmentAPICall() {
    APIManager().removeAttachment(widget.patient.bookingId.toString()).then(
        (value) {
      if (value.statusCode == 1) {
        Commonfunctions.instance
            .showDialogOk(context, "Attachment removed successfully");
      } else {
        Commonfunctions.instance.showDialogOk(
            context, "Unable to remove attachment, Please try again.");
      }
    }).catchError((error) {
      Commonfunctions.instance.showDialogOk(context,
          "Unable to remove attachment. Please try again. Contact system administrator if the issue persist.");
    }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
        context,
        "Unable to remove attachment. Please try again. Contact system administrator if the issue persist \n\n$error"));
  }

  void downloadFile() {
    ProgressDialog progressDialog = ProgressDialog(context);
    progressDialog.show();

    APIManager().downloadAttachment(widget.patient.bookingId!).then((value) {
      progressDialog.hide();
      try {
        if (value.statusCode == 1) {
          var ext = value.documentType ?? "";
          if (ext.toLowerCase().contains("png") ||
              ext.toLowerCase().contains("jpg") ||
              ext.toLowerCase().contains("jpeg")) {
            saveImageFromBase64String(value.documentData!).then((file) {
              openFileInDefaultApp(file.path);
            });
          } else if (ext.toLowerCase().contains("pdf")) {
            savePdfFromBase64String(value.documentData!).then((file) {
              openFileInDefaultApp(file.path);
            });
          }

          setState(() {});
        } else {
          Commonfunctions.instance
              .showDialogOk(context, LisString.errorMessageOnAPICalledFailed);
        }
      } on Exception catch (e) {
        // Handle network exceptions here
        print('Exception occurred: $e');
        Commonfunctions.instance.showDialogOk(
            context, 'An error occurred while downloading the file.');
      }
    });
  }

  Future<File> saveImageFromBase64String(String base64String) async {
    final bytes = base64.decode(base64String);
    final appDir = await getApplicationDocumentsDirectory();
    final imageFile = File('${appDir.path}/image.png');
    await imageFile.writeAsBytes(bytes);
    return imageFile;
  }

  Future<File> savePdfFromBase64String(String base64String) async {
    final bytes = base64.decode(base64String);
    final appDir = await getApplicationDocumentsDirectory();
    final pdfFile = File('${appDir.path}/attachment.pdf');
    await pdfFile.writeAsBytes(bytes);
    return pdfFile;
  }

  void getFileFromSystem() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf', 'png', 'jpeg'],
    );

    if (result != null) {
      widget.patient.fileAttached = true;
      widget.patient.fileExtension =
          getFileExtension(result.files.single.path.toString());
      widget.patient.localFilePath = result.files.single.path.toString();
      widget.patient.fileUploaded = false;

      uploadAttachment();

      setState(() {});
    } else {
      // User canceled the picker
      print("User canceled the picker");
    }
  }

  bool isFileAttached() {
    return widget.patient.fileAttached ?? false;
  }

  bool isFileUploaded() {
    return widget.patient.fileUploaded ?? false;
  }

  void uploadAttachment() {
    if (isFileAttached() && !isFileUploaded()) {
      var file = File(widget.patient.localFilePath!);
      APIManager()
          .uploadAttachment(widget.patient.bookingId.toString(),
              getBase64FromFile(file), getFileExtension(file.path.toString()))
          .then((value) {
        if (value.statusCode == 1) {
          Commonfunctions.instance
              .showDialogOk(context, "Attachment uploaded successfully.");
          widget.patient.fileUploaded = true;

          setState(() {});
        }
      });
    }
  }

  void openFileInDefaultApp(String filePath) async {
    if (await File(filePath).exists()) {
      if (Platform.isWindows) {
        await Process.run('start', [filePath], runInShell: true);
      } else if (Platform.isMacOS) {
        await Process.run('open', [filePath]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [filePath]);
      } else {
        print('Opening files is not supported on this platform.');
      }
    } else {
      print('File not found: $filePath');
    }
  }

  String getFileExtension(String fileName) {
    return ".${fileName.split('.').last}";
  }

  String getBase64FromFile(File uploadFile) {
    List<int> imageBytes = uploadFile.readAsBytesSync();
    return base64Encode(imageBytes);
  }
}
