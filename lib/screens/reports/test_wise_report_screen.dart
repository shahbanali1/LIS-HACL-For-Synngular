import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/test_details_model.dart';
import 'package:lis_desktop_app/models/test_name_model.dart';
import 'package:lis_desktop_app/models/test_wise_report_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/reports/add_test_in_test_wise_report.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:pluto_grid_export/pluto_grid_export.dart' as pluto_grid_export;

class TestWiseReportScreen extends StatefulWidget {
  const TestWiseReportScreen({super.key});

  @override
  State<TestWiseReportScreen> createState() => _TestWiseReportScreenState();
}

class _TestWiseReportScreenState extends State<TestWiseReportScreen> {
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  TestNameList? selectedTestName;
  late Future<TestNameModel> getTestNameList;
  TestWiseReportModel? reportListModel;
  PlutoGridStateManager? stateManager;
  final List<PlutoRow> rows = [];

  @override
  void initState() {
    super.initState();
    getTodayFromDate();
    getTodayToDate();
    getCenterName();
  }

  //TestNameList testNameListInit = TestNameList(crmId: " ",testName: "Choose Test");

  void getCenterName() async {
    getTestNameList = APIManager().getTestNameListAPI();
  }

  void getTodayFromDate() {
    DateTime today = DateTime.now();

    fromDate = "${today.day} - ${today.month} - ${today.year} ";
    final fromDateWithoutTime = DateTime(today.year, today.month, today.day);
    fromDateLong = fromDateWithoutTime;
  }

  void getTodayToDate() {
    DateTime today = DateTime.now();

    toDate = "${today.day} - ${today.month} - ${today.year}";
    final toDateWithoutTime =
        DateTime(today.year, today.month, today.day, 23, 59, 59);
    toDateLong = toDateWithoutTime;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Padding(
        padding: const EdgeInsets.only(top: 18.0, bottom: 18, right: 18),
        child: Container(
            alignment: Alignment.topCenter,
            height: UIHelper.getInnerScreenHeight(context),
            decoration: const BoxDecoration(
              color: Color.fromARGB(128, 33, 47, 60),
              borderRadius: BorderRadius.all(
                Radius.circular(32),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Text(
                        "Test Wise Report",
                        style: TextStyle(color: Colors.white),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.close,
                          color: LisColor.colorRed,
                        ),
                      ),
                    ],
                  ),
                  filterAndRefresh(),
                  const SizedBox(height: 10),
                  selectedTestName != null
                      ? FutureBuilder(
                          future: APIManager().getTestWiseReportList(
                            fromDateLong!.millisecondsSinceEpoch,
                            toDateLong!.millisecondsSinceEpoch,
                            selectedTestName!.crmId.toString(),
                          ),
                          builder: ((context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Expanded(
                                child: Center(
                                    child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      LisColor.secondaryColor),
                                )),
                              );
                            } else if (snapshot.hasError) {
                              return Center(
                                  child: Text(
                                      'Report not found: ${snapshot.error}'));
                            } else {
                              final data = snapshot.data;
                              reportListModel = data;
                              return Expanded(
                                  child: getReportListWidget(data!));
                            }
                          }))
                      : const Expanded(
                          child: Text(
                              "Please select test from dropdown to show test result."))
                ],
              ),
            )),
      ),
    );
  }

  Widget getReportListWidget(TestWiseReportModel reportModel) {
    if (reportModel.reports!.isEmpty) {
      return const Center(
          child: Text(
        "No report found in selected date range and booking center",
        style: TextStyle(color: LisColor.colorWhite),
      ));
    } else {
      return PlutoGrid(
        mode: PlutoGridMode.select,
        columns: getColumnsForTest(),
        rows: buildRows(reportListModel!),
        onLoaded: (PlutoGridOnLoadedEvent event) {
          stateManager = null;
          event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
          stateManager = event.stateManager;
          stateManager!.setShowColumnFilter(true);
        },
        onSelected: (event) {
          TestDetails testDetails = event.row!.cells["id"]!.value;
          String crmId = testDetails.crmId.toString();
          print("CRM ID " + crmId);
        },
        onChanged: (PlutoGridOnChangedEvent event) {
          print(event);
        },
        configuration: const PlutoGridConfiguration.dark(
            columnSize:
                PlutoGridColumnSizeConfig(autoSizeMode: PlutoAutoSizeMode.none),
            style: PlutoGridStyleConfig.dark(
                rowColor: LisColor.backgroundColorDark,
                gridBackgroundColor: LisColor.backgroundColorDark),
            scrollbar: PlutoGridScrollbarConfig(
                isAlwaysShown: true,
                scrollbarThickness: 10,
                scrollbarThicknessWhileDragging: 10,
                onlyDraggingThumb: false)),
      );
    }
  }

  List<PlutoRow> buildRows(TestWiseReportModel testWiseReportModel) {
    List<PlutoRow> rows = [];

    int sno = 1;
    if (reportListModel!.statusCode == 1 && reportListModel!.reports != null) {
      for (Reports reportList in testWiseReportModel.reports!) {
        rows.add(
          PlutoRow(
            cells: getCellsForTest(sno, reportList),
          ),
        );
        sno = sno + 1;
      }
    }

    return rows;
  }

  List<PlutoColumn> getColumnsForTest() {
    List<PlutoColumn> columns = [];

    columns.add(getPlutoColumn(
      "S No",
      "1",
      PlutoColumnType.text(),
      columnWidth: 70,
    ));

    columns.add(
        getPlutoColumn("Date", "2", PlutoColumnType.text(), columnWidth: 120));

    columns.add(getPlutoColumn("HMIS No", "3", PlutoColumnType.text()));

    columns.add(getPlutoColumn("Center Name", "4", PlutoColumnType.text(),
        columnWidth: 120));

    columns.add(getPlutoColumn("Name", "6", PlutoColumnType.text()));

    columns.add(
        getPlutoColumn("Age", "5", PlutoColumnType.text(), columnWidth: 100));

    columns.add(getPlutoColumn("Gender", "10", PlutoColumnType.text(),
        columnWidth: 100));

    // columns.add(getPlutoColumn("Mobile", "7", PlutoColumnType.text(),
    //     columnWidth: 120));

    columns.add(getPlutoColumn("Test Name", "8", PlutoColumnType.text()));

    columns.add(getPlutoColumn("Result", "9", PlutoColumnType.text()));

    columns.add(
        getPlutoColumn("Result Authenticated", "11", PlutoColumnType.text()));

    return columns;
  }

  Map<String, PlutoCell> getCellsForTest(int serialNo, Reports reports) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    cells.putIfAbsent("1", () => getCell("1", serialNo.toString()));
    cells.putIfAbsent(
        "2",
        () => getCell(
            "2",
            Commonfunctions.instance
                .getFormatedDateFromTimestampDDMMYYYY(reports.bookingDate!)));
    cells.putIfAbsent("3", () => getCell("3", reports.hmisNumber));
    cells.putIfAbsent("4", () => getCell("4", reports.centerName));
    cells.putIfAbsent(
        "6", () => getCell("6", "${reports.firstName} ${reports.lastName}"));
    cells.putIfAbsent(
        "5",
        () => getCell("5",
            Commonfunctions.instance.getAgeRelative(reports.ageTimestamp)));
    cells.putIfAbsent("10", () => getCell("10", reports.gender));

    // cells.putIfAbsent("7", () => getCell("7", reports.mobileNumber));
    cells.putIfAbsent("8", () => getCell("8", reports.testName));
    cells.putIfAbsent("9", () => getCell("9", reports.resultValue));
    cells.putIfAbsent("11",
        () => getCell("11", getAuthenticateStatus(reports.approvedByDoctor!)));

    return cells;
  }

  String getAuthenticateStatus(bool status) {
    String authStatus = "No";
    if (status) {
      authStatus = "Yes";
    }
    return authStatus;
  }

  //getAgeRelative

  PlutoCell getCell(
    String key,
    dynamic value,
  ) {
    return PlutoCell(value: value);
  }

  PlutoColumn getPlutoColumn(String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth,
      PlutoColumnSort sort = PlutoColumnSort.none}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: false,
      readOnly: true,
      sort: sort,
      width: columnWidth,
      renderer: (rendererContext) {
        Color textColor = Colors.white;

        return Text(
          rendererContext.cell.value.toString(),
          style: TextStyle(
            color: textColor,
          ),
        );
      },
    );
  }

  Widget filterAndRefresh() {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: LisColor.backgroundColorLight,
        borderRadius: BorderRadius.all(
          Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "From Date",
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                const SizedBox(
                  height: 4,
                ),
                SizedBox(
                  width: 165,
                  height: 32,
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.calendar_month,
                      color: Colors.white,
                    ),
                    label: Text(fromDate),
                    onPressed: () {
                      showDatePicker(
                        context: context,
                        initialDate: fromDateLong ?? DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                        useRootNavigator: false,
                      ).then((date) {
                        if (date != null) {
                          final fromDateWithoutTime =
                              DateTime(date.year, date.month, date.day);

                          if (toDateLong != null &&
                                  toDateLong!.isAfter(fromDateWithoutTime) ||
                              toDateLong!
                                  .isAtSameMomentAs(fromDateWithoutTime)) {
                            // Calculate the difference in days
                            final differenceInDays = toDateLong!
                                .difference(fromDateWithoutTime)
                                .inDays;

                            // Check if the difference is within 31 days
                            if (differenceInDays <= 31) {
                              fromDate =
                                  "${date.day} - ${date.month} - ${date.year}";
                              fromDateLong = fromDateWithoutTime;
                              setState(() {});
                            } else {
                              Commonfunctions.instance.showDialogOk(context,
                                  "Date Range Difference should not be more than 31 days");
                            }
                          } else {
                            Commonfunctions.instance.showDialogOk(context,
                                "From date should be before or equal to toDate");
                          }

                          // final fromDateWithoutTime =
                          //     DateTime(date.year, date.month, date.day);

                          // if (toDateLong != null &&
                          //         toDateLong!.isAfter(fromDateWithoutTime) ||
                          //     toDateLong!
                          //         .isAtSameMomentAs(fromDateWithoutTime)) {
                          //   fromDate =
                          //       "${date.day} - ${date.month} - ${date.year}";

                          //   fromDateLong = fromDateWithoutTime;

                          //   setState(() {});
                          // } else {
                          //   Commonfunctions.instance.showDialogOk(context,
                          //       "From date should be before or equal to toDate");
                          // }
                        }
                      });
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(LisColor
                          .backgroundColorDark), // Set your desired background color here
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              width: 16,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("To Date",
                    style: TextStyle(color: LisColor.colorWhite)),
                const SizedBox(
                  height: 4,
                ),
                SizedBox(
                  width: 165,
                  height: 32,
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.calendar_month,
                      color: Colors.white,
                    ),
                    label: Text(toDate),
                    onPressed: () {
                      showDatePicker(
                              context: context,
                              initialDate: toDateLong ?? DateTime.now(),
                              // firstDate: DateTime(
                              //     DateTime.now().year, DateTime.now().month, 1),
                              firstDate: fromDateLong!,
                              lastDate: DateTime.now())
                          .then((date) {
                        if (date != null) {
                          // final toDateWithoutTime = DateTime(
                          //     date.year, date.month, date.day, 23, 59, 59);

                          // if (fromDateLong != null &&
                          //         fromDateLong!.isBefore(toDateWithoutTime) ||
                          //     fromDateLong!
                          //         .isAtSameMomentAs(toDateWithoutTime)) {
                          //   toDate =
                          //       "${date.day} - ${date.month} - ${date.year}";

                          //   toDateLong = toDateWithoutTime;
                          //   setState(() {});
                          // } else {
                          //   Commonfunctions.instance.showDialogOk(context,
                          //       "To date should be After or equal to FromDate");
                          // }
                          final toDateWithoutTime = DateTime(
                              date.year, date.month, date.day, 23, 59, 59);

                          if (fromDateLong != null &&
                                  fromDateLong!.isBefore(toDateWithoutTime) ||
                              fromDateLong!
                                  .isAtSameMomentAs(toDateWithoutTime)) {
                            // Calculate the difference in days
                            final differenceInDays = toDateWithoutTime
                                .difference(fromDateLong!)
                                .inDays;

                            if (differenceInDays <= 31) {
                              toDate =
                                  "${date.day} - ${date.month} - ${date.year}";
                              toDateLong = toDateWithoutTime;
                              setState(() {});
                            } else {
                              Commonfunctions.instance.showDialogOk(context,
                                  "Date range Difference should not be more than 31 days");
                            }
                          } else {
                            Commonfunctions.instance.showDialogOk(context,
                                "To date should be After or equal to FromDate");
                          }
                        }
                      });
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(LisColor
                          .backgroundColorDark), // Set your desired background color here
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              width: 16,
            ),
            filterByTest(),
            const Spacer(),
            Row(
              children: [
                SizedBox(
                  height: 30,
                  child: ElevatedButton.icon(
                    style: LisStyles.submitButtonStyleGreen,
                    onPressed: () {
                      _defaultExportGridAsCSVCompatibleWithExcel();
                    },
                    icon: const Icon(
                      Icons.arrow_downward,
                      color: LisColor.colorWhite,
                      size: 16,
                    ), // Add your desired icon here
                    label: const Text(
                      "Export",
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 16,
                ),
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    style: LisStyles.selectedButtonStyle,
                    child: const Text(
                      'Refresh',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      callWorkListApi(fromDateLong!.millisecondsSinceEpoch,
                          toDateLong!.millisecondsSinceEpoch);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _defaultExportGridAsCSVCompatibleWithExcel() async {
    String formattedDateTime =
        "${fromDateLong!.day}_${fromDateLong!.month}_${fromDateLong!.year} to ${toDateLong!.day}_${toDateLong!.month}_${toDateLong!.year} _${selectedTestName!.testName.toString()}";

    // Append the formatted date and time to the title
    String title = "TestReport_$formattedDateTime";
    var exportCSV = pluto_grid_export.PlutoGridExport.exportCSV(stateManager!);

    var exported = const Utf8Encoder().convert(
        // FIX Add starting \u{FEFF} / 0xEF, 0xBB, 0xBF
        // This allows open the file in Excel with proper character interpretation
        // See https://stackoverflow.com/a/155176
        '\u{FEFF}$exportCSV');
    await FileSaver.instance
        .saveFile(name: "$title.csv", bytes: exported, ext: ".csv");
    showMessage();
  }

  void showMessage() {
    Commonfunctions.instance.showDialogOk(
        context, "Report Exported successfully, Please check downloads");
  }

  callWorkListApi(int fromDate, int toDate) {
    setState(() {});
  }

  Widget filterByTest() {
    return FutureBuilder(
        future: getTestNameList,
        builder: ((context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Expanded(
              child: Center(
                  child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(LisColor.secondaryColor),
              )),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Test not found: ${snapshot.error}'));
          } else {
            final data = snapshot.data;
            if (data != null && data.testNameList!.isNotEmpty) {
              if (selectedTestName == null ||
                  selectedTestName!.crmId.toString().isEmpty) {
                selectedTestName = data.testNameList![0];
              }
            }
            return getCenterWidget(data!.testNameList!);
          }
        }));
  }

  Widget getCenterWidget(List<TestNameList> listTestName) {
    return Row(
      children: [
        SizedBox(
          width: 300,
          height: 35,
          child: DropdownButtonFormField<TestNameList>(
            value: selectedTestName,
            decoration: LisStyles.dropDownWhiteButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            items: listTestName
                .map<DropdownMenuItem<TestNameList>>((TestNameList value) {
              return DropdownMenuItem<TestNameList>(
                value: value,
                child: Text(
                  value.testName!,
                  style: LisStyles.dropDownButtonMenuItemsTextStyle,
                ),
              );
            }).toList(),
            onChanged: (TestNameList? value) {
              setState(() {
                selectedTestName = value;
              });
            },
          ),
        ),
        // const SizedBox(
        //   width: 16,
        // ),
        // Visibility(
        //   visible: SharedPreferenceData().getUserType() == 0 &&
        //       SharedPreferenceData().getRoleCode() == LisConstants.admin,
        //   child: SizedBox(
        //     height: 30,
        //     child: ElevatedButton(
        //       style: LisStyles.selectedButtonStyle,
        //       child: const Text(
        //         'Add Test',
        //         style: TextStyle(color: LisColor.colorWhite),
        //       ),
        //       onPressed: () {
        //         getAddTestView();
        //       },
        //     ),
        //   ),
        // ),
      ],
    );
  }

  void getAddTestView() {
    showDialog(
      context: context,
      builder: (context) => const FractionallySizedBox(
        widthFactor: .4,
        heightFactor: .5,
        child: Dialog(
          child: AddTestInTestWiseReport(),
        ),
      ),
    ).then((value) {
      if (value != null && value is int && value == 1) {
        selectedTestName = TestNameList(crmId: "", testName: "Choose Test");
        getCenterName();

        setState(() {});
      }
    });
  }
}
