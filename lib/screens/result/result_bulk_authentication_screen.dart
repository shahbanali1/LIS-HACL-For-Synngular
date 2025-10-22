import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/igra_models/igra_bulk_test_authentication_model.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/models/patient_test.dart';
import 'package:lis_desktop_app/models/save_test_result_request.dart';
import 'package:lis_desktop_app/models/test_help_value.dart';
import 'package:lis_desktop_app/models/test_result.dart';
import 'package:lis_desktop_app/models/test_value_range.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/comment_result_selection_screen.dart';
import 'package:lis_desktop_app/screens/generic_comment_result_selection_screen.dart';
import 'package:lis_desktop_app/screens/help_value_selection_screen.dart';
import 'package:lis_desktop_app/screens/reports/test_audit_report.dart';
import 'package:lis_desktop_app/storage/igra_test_and_result_store.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/input_dialog.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:lis_desktop_app/widgets/blinking_widget.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:uuid/uuid.dart';

class ResultsBulkAuthenticationScreen extends StatefulWidget {
  final List<String> patientList;
  const ResultsBulkAuthenticationScreen({super.key, required this.patientList});

  @override
  State<StatefulWidget> createState() => ResultBulkAuthenticationScreenState();
}

class ResultBulkAuthenticationScreenState
    extends State<ResultsBulkAuthenticationScreen> {
  late PlutoGridStateManager? stateManager;
  String rejectReason = "";

  @override
  void initState() {
    super.initState();
    IgraTestAndResultStore().getBox().clear();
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
                    const Text(
                      "Patients Result",
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    const Spacer(),
                    IconButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await IgraTestAndResultStore().getBox().clear();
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
                    const Text(
                      "",
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    const Spacer(),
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

  // bool isResultSavedOrAuthorized() {
  //   bool isResutSaved = false;
  //   List<PlutoRow> rows = stateManager!.checkedRows;

  //   for (PlutoRow pr in rows) {
  //     TestAndResult tar = pr.cells["id"]!.value;
  //     TestResult result = tar.result!;
  //     if (result.isSavedOnCrm() || result.approvedByDoctor == true) {
  //       isResutSaved = true;
  //     }
  //   }
  //   return isResutSaved;
  // }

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
  //       if (tar.test!.crmProfileId == profileId && result.isSavedOnCrm()) {
  //         isAnyProfileResultSaved = true;
  //         break outerLoop; // Exit both loops
  //       }
  //     }
  //   }
  //   return isAnyProfileResultSaved;
  // }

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
    for (PlutoRow pr in rows) {
      GetBulkTests tar = pr.cells["id"]!.value;
      TestResult result = tar.result!;

      if ((result.resultValue == null || result.resultValue!.isEmpty) &&
          (result.resultValueHtml == null || result.resultValueHtml!.isEmpty)) {
        continue;
      }

      if (!result.isSavedOnCrm()) {
        continue;
      }

      if (result.approvedByDoctor != null &&
          result.approvedByDoctor! &&
          result.publishedBy == "0") {
        continue;
      }

      APIManager()
          .authorizeTestResult(result.resultId!, resultType)
          .then((value) {
        if (value.statusCode == 1) {
          setState(() {
            result.approvedByDoctor = true;
            result.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
            result.isSelected = false;
            tar.result = result;
            pr.setChecked(false);
            IgraTestAndResultStore().add(tar);
          });
        } else {
          Commonfunctions.instance
              .showDialogOk(context, value.message.toString());
        }
      });
    }
  }

  void saveResultData() {
    List<PlutoRow> rows = stateManager!.checkedRows;

    if (rows.isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select test(s) to save");
      return;
    }

    for (PlutoRow pr in rows) {
      GetBulkTests tar = pr.cells["id"]!.value;
      TestResult result = tar.result!;
      PatientTest test = tar.test!;

      if (result.isSavedOnCrm()) {
        continue;
      }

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
          .getSaveTestResultRequest(test.lisBookingInfoId!, result, "");
      APIManager().saveTestResult(request).then((value) {
        if (value.statusCode == 1) {
          setState(() {
            result.resultId = value.lisPatientResultId;
            result.setSavedOnCrm(true);
            result.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
            result.isSelected = false;
            tar.result = result;
            pr.setChecked(false);
            IgraTestAndResultStore().add(tar);
          });
        } else {
          Commonfunctions.instance
              .showDialogOk(context, value.message.toString());
        }
      }).catchError((error) {
        Commonfunctions.instance.showDialogOk(context, error.toString());
      }).onError((error, stackTrace) =>
          Commonfunctions.instance.showDialogOk(context, error.toString()));
    }
  }

  void smartSelect() {
    var isSelected = false;

    for (PlutoRow pc in stateManager!.rows) {
      GetBulkTests tar = pc.cells["id"]!.value;
      if (tar.result != null &&
          (tar.result!.resultValue != null ||
              tar.result!.resultValueHtml != null) &&
          (tar.result!.resultValue!.isNotEmpty ||
              tar.result!.resultValueHtml!.isNotEmpty) &&
          !tar.result!.isSavedOnCrm()) {
        tar.result!.isSelected = true;
        IgraTestAndResultStore().add(tar);
        pc.setChecked(true);
        isSelected = true;
      }
    }

    if (!isSelected) {
      for (PlutoRow pc in stateManager!.rows) {
        GetBulkTests tar = pc.cells["id"]!.value;
        if (tar.result != null &&
            (tar.result!.resultValue != null ||
                tar.result!.resultValueHtml != null) &&
            (tar.result!.resultValue!.isNotEmpty ||
                tar.result!.resultValueHtml!.isNotEmpty) &&
            tar.result!.approvedByDoctor != null &&
            tar.result!.approvedByDoctor == false) {
          tar.result!.isSelected = true;
          IgraTestAndResultStore().add(tar);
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

    columns.add(getPlutoColumn("Name", "patient_name", PlutoColumnType.text(),
        columnWidth: 250));

    columns.add(getPlutoColumn("Gender", "gender", PlutoColumnType.text(),
        columnWidth: 80));

    columns.add(
        getPlutoColumn("Age", "age", PlutoColumnType.text(), columnWidth: 100));

    columns.add(getPlutoColumn("Test Name", "test", PlutoColumnType.text(),
        columnWidth: 250));

    columns.add(getResultPlutoColumn(
        "Result Value", "result", PlutoColumnType.text(),
        columnWidth: 150));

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
        GetBulkTests tar = rendererContext.row.cells["id"]!.value;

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
        GetBulkTests testAndResult = rendererContext.row.cells["id"]!.value;
        // rendererContext.row.setChecked(testAndResult.result!.isSelected);
        return getInputResultCellWidget(testAndResult);
      },
    );
  }

  bool isNumeric(String input) {
    final regex = RegExp(r'^\d*\.?\d*$');
    return regex.hasMatch(input);
  }

  Widget getInputResultCellWidget(GetBulkTests testAndResult) {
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
        IgraTestAndResultStore().add(testAndResult);
      }
    }

    return Row(
      children: [
        SizedBox(
          width: 90,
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
        Visibility(
          visible: !getIsReadOnly(testAndResult),
          child: IconButton(
            onPressed: () {
              if (resultType == null ||
                  resultType.toLowerCase().contains("num")) {
                prompt(
                  context,
                  initialValue: testAndResult.result!.resultValue,
                  title:
                      Text("Result Input For ${testAndResult.test!.testName!}"),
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
                  IgraTestAndResultStore().add(testAndResult);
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
                          testAndResult.result!.resultValue!.toLowerCase(),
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

                  IgraTestAndResultStore().add(testAndResult);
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
                  IgraTestAndResultStore().add(testAndResult);
                });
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
        GetBulkTests testAndResult = rendererContext.row.cells["id"]!.value;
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
              );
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
        GetBulkTests testAndResult = rendererContext.row.cells["id"]!.value;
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
                IgraTestAndResultStore().add(testAndResult);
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
        GetBulkTests testAndResult = rendererContext.row.cells["id"]!.value;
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
              visible: authorised,
              child: Icon(
                Icons.task_alt,
                size: 18,
                color: getIsReadOnly(testAndResult)
                    ? LisColor.successColor
                    : LisColor.warningColor,
              ),
            )
          ],
        );
      },
    );
  }

  PlutoCell getCell(
    dynamic value,
  ) {
    return PlutoCell(value: value);
  }

  Map<String, PlutoCell> getCellsForRow(int sno, GetBulkTests testAndResult) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    cells.putIfAbsent("sno", () => getCell(sno));

    cells.putIfAbsent(
        "status",
        () => getCell({
              "saved": testAndResult.result!.isSavedOnCrm(),
              "authorised": testAndResult.result!.isAuthorized
            }));
    cells.putIfAbsent("patient_name",
        () => getCell(ResultsUtility.fixNullString(testAndResult.patientName)));
    cells.putIfAbsent("gender",
        () => getCell(ResultsUtility.fixNullString(testAndResult.gender)));
    cells.putIfAbsent(
        "age",
        () => getCell(
            Commonfunctions.instance.getAgeRelative(testAndResult.dob)));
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
    cells.putIfAbsent("id", () => getCell(testAndResult));
    return cells;
  }

  List<PlutoRow> buildRows(List<GetBulkTests> data) {
    List<PlutoRow> rows = [];

    data.sort((a, b) => a.test!.tranId!.compareTo(b.test!.tranId!));

    int sno = 1;
    for (GetBulkTests testAndResult in data) {
      testAndResult.result ??= buildTestResultForTest(testAndResult.test!,
          testAndResult.gender.toString(), testAndResult.age.toString());
      testAndResult =
          performaCalculationsAndCheckDependency(testAndResult, data);
      testAndResult = ResultsUtility.validateTestValueRangeForIgra(
          testAndResult,
          testAndResult.gender.toString(),
          testAndResult.age.toString());

      if (testAndResult.result != null &&
          testAndResult.result!.approvedByDoctor != null &&
          testAndResult.result!.approvedByDoctor == true &&
          SharedPreferenceData().getRoleCode() == 3) {
        testAndResult.result!.isReadOnly = true;
      } else if (testAndResult.result != null &&
          testAndResult.result!.publishedBy != null &&
          testAndResult.result!.publishedBy == "0") {
        testAndResult.result!.isReadOnly = true;
      }

      rows.add(
        PlutoRow(
          cells: getCellsForRow(sno, testAndResult),
        ),
      );
      sno = sno + 1;
    }

    return rows;
  }

  bool getIsReadOnly(GetBulkTests testAndResult) {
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

  GetBulkTests performaCalculationsAndCheckDependency(
      GetBulkTests tas, List<GetBulkTests> tasList) {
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
        orElse: () => GetBulkTests(),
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
        //tas.result!.resultValue = "";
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
              testResult.resultValue!.isNotEmpty) {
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

  TestResult buildTestResultForTest(PatientTest pt, String gender, String age) {
    var masterTest = MasterTestStore().findByCrmTestId(pt.testId!);

    var testResult = TestResult(pt.testId,
        resultId: const Uuid().v4(),
        testBookingId: pt.lisBookingInfoId,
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
    testResult.analyserName = pt.analyserName;
    testResult.approvedByDoctor = false;
    testResult.resultFlag = 0;
    var ageIndays = int.parse(ResultsUtility.fixNullString(age)) * 365;
    for (TestValueRange tv in masterTest.testValueRange!) {
      if (tv.ageFromInDays! <= ageIndays && tv.ageToInDays! >= ageIndays) {
        if (gender.toLowerCase().startsWith("m")) {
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

  void saveResultsToLocal(IGRABulkTestAuthenticationModel data) async {
    for (GetBulkTests testAndResult in data.getBulkTests ??= []) {
      testAndResult.result ??= buildTestResultForTest(testAndResult.test!,
          testAndResult.gender.toString(), testAndResult.age.toString());
      testAndResult = ResultsUtility.validateTestValueRangeForIgra(
          testAndResult,
          testAndResult.gender.toString(),
          testAndResult.age.toString());
      IgraTestAndResultStore().add(testAndResult);
    }
  }

  Widget getGrid(IGRABulkTestAuthenticationModel data) {
    saveResultsToLocal(data);
    return ValueListenableBuilder(
      valueListenable: IgraTestAndResultStore().getBox().listenable(),
      builder: (context, value, child) {
        return PlutoGrid(
          mode: PlutoGridMode.readOnly,
          columns: getColumns(),
          rows: buildRows(IgraTestAndResultStore().getBox().values.toList()),
          onLoaded: (PlutoGridOnLoadedEvent event) {
            event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
            stateManager = event.stateManager;
            stateManager!.setShowColumnFilter(true);
          },
          configuration: const PlutoGridConfiguration.dark(
              columnSize: PlutoGridColumnSizeConfig(
                  autoSizeMode: PlutoAutoSizeMode.none),
              style: PlutoGridStyleConfig.dark(
                  checkedColor: LisColor.infoColor,
                  borderColor: Colors.white12,
                  activatedColor: Color.fromARGB(100, 3, 168, 244),
                  enableRowColorAnimation: true,
                  cellTextStyle: TextStyle(fontSize: 11, color: Colors.white),
                  rowColor: LisColor.backgroundColorDark,
                  gridBackgroundColor: LisColor.backgroundColorDark),
              scrollbar: PlutoGridScrollbarConfig(
                  isAlwaysShown: true,
                  scrollbarThickness: 10,
                  scrollbarThicknessWhileDragging: 10,
                  onlyDraggingThumb: false)),
        );
      },
    );
  }

  Widget loadTestResults() {
    return Expanded(
      child: FutureBuilder(
        future: APIManager().igraBulkTestAuthonticationAPI(widget.patientList),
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
}
