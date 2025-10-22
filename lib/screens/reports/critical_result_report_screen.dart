import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/reject_models/rejected_sample_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:pluto_grid_export/pluto_grid_export.dart' as pluto_grid_export;

class CriticalResultReportScreen extends StatefulWidget {
  const CriticalResultReportScreen({super.key});

  @override
  State<CriticalResultReportScreen> createState() =>
      _CriticalResultReportScreenState();
}

class _CriticalResultReportScreenState
    extends State<CriticalResultReportScreen> {
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  RejectedSampleModel? rejectedSampleModel;
  late PlutoGridStateManager stateManager;
  final List<PlutoRow> rows = [];

  @override
  void initState() {
    super.initState();
    getTodayFromDate();
    getTodayToDate();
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
                        "Critical Test Report",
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
                  FutureBuilder(
                      future: APIManager().getCriticalPatientDetailsAPI(
                        fromDateLong!.millisecondsSinceEpoch,
                        toDateLong!.millisecondsSinceEpoch,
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
                              child:
                                  Text('Report not found: ${snapshot.error}'));
                        } else {
                          final data = snapshot.data;
                          rejectedSampleModel = data;
                          return Expanded(child: getReportListWidget(data!));
                        }
                      }))
                ],
              ),
            )),
      ),
    );
  }

  Widget getReportListWidget(RejectedSampleModel reportModel) {
    if (reportModel.rejectSampleList!.isEmpty) {
      return const Center(
          child: Text(
        "No critical report found in selected date range.",
        style: TextStyle(color: LisColor.colorWhite),
      ));
    } else {
      return PlutoGrid(
        mode: PlutoGridMode.select,
        columns: getColumnsForTest(),
        rows: buildRows(rejectedSampleModel!),
        onLoaded: (PlutoGridOnLoadedEvent event) {
          event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
          stateManager = event.stateManager;
          stateManager.setShowColumnFilter(true);
        },
        onSelected: (event) {},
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

  List<PlutoRow> buildRows(RejectedSampleModel rejectedSampleModel) {
    List<PlutoRow> rows = [];

    int sno = 1;
    if (rejectedSampleModel.statusCode == 1 &&
        rejectedSampleModel.rejectSampleList != null) {
      for (RejectSampleList reportList
          in rejectedSampleModel.rejectSampleList!) {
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
      columnWidth: 100,
    ));

    columns.add(getPlutoColumn(
      "Booking Date",
      "5",
      PlutoColumnType.text(),
      columnWidth: 130,
    ));

    columns.add(getPlutoColumn("Order No", "12", PlutoColumnType.text()));

    columns.add(getPlutoColumn("HMIS NO", "2", PlutoColumnType.text()));

    columns.add(getPlutoColumn(
      "Type",
      "9",
      PlutoColumnType.text(),
      columnWidth: 150,
    ));

    columns.add(getPlutoColumn("Name", "6", PlutoColumnType.text()));

    columns.add(getPlutoColumn(
      "Age",
      "7",
      PlutoColumnType.text(),
      columnWidth: 100,
    ));

    columns.add(getPlutoColumn(
      "Gender",
      "8",
      PlutoColumnType.text(),
      columnWidth: 100,
    ));

    columns.add(getPlutoColumn(
      "Barcode",
      "3",
      PlutoColumnType.text(),
      columnWidth: 120,
    ));

    columns.add(getPlutoColumn("Test Name", "4", PlutoColumnType.text()));

    columns.add(getPlutoColumn("Result Value", "11", PlutoColumnType.text()));

    columns
        .add(getPlutoColumn("Reference Range", "10", PlutoColumnType.text()));

    return columns;
  }

  Map<String, PlutoCell> getCellsForTest(
      int serialNo, RejectSampleList rejectSample) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    cells.putIfAbsent("1", () => getCell("1", serialNo.toString()));
    cells.putIfAbsent("2",
        () => getCell("2", ResultsUtility.fixNullString(rejectSample.hmisNo)));
    cells.putIfAbsent("3",
        () => getCell("3", ResultsUtility.fixNullString(rejectSample.barcode)));
    cells.putIfAbsent(
        "4",
        () =>
            getCell("4", ResultsUtility.fixNullString(rejectSample.testName)));
    cells.putIfAbsent(
        "5",
        () => getCell(
            "5",
            Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(
                rejectSample.bookingDate!)));
    cells.putIfAbsent(
        "6",
        () =>
            getCell("6", "${rejectSample.firstName} ${rejectSample.lastName}"));
    cells.putIfAbsent(
        "7",
        () => getCell(
            "7",
            Commonfunctions.instance
                .getAgeRelative(rejectSample.ageTimestamp)));
    // cells.putIfAbsent(
    //     "7",
    //     () => getCell(
    //         "7", ResultsUtility.fixNullString(rejectSample.ageTimestamp)));

    cells.putIfAbsent("8",
        () => getCell("8", ResultsUtility.fixNullString(rejectSample.gender)));

    cells.putIfAbsent(
        "9",
        () => getCell(
            "9", ResultsUtility.fixNullString(rejectSample.registrationType)));

    cells.putIfAbsent(
        "10",
        () => getCell(
            "10", ResultsUtility.fixNullString(rejectSample.rejectedBy)));

    cells.putIfAbsent(
        "11",
        () => getCell(
            "11", ResultsUtility.fixNullString(rejectSample.rejectionRegion)));

    cells.putIfAbsent(
        "12",
        () => getCell(
            "12", ResultsUtility.fixNullString(rejectSample.orderNumber)));

    return cells;
  }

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
              width: 30,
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
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now())
                          .then((date) {
                        if (date != null) {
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
        "${fromDateLong!.year}_${fromDateLong!.month}_${fromDateLong!.day} to ${toDateLong!.year}_${toDateLong!.month}_${toDateLong!.day}";

    // Append the formatted date and time to the title
    String title = "CriticalTestReport_$formattedDateTime";
    var exportCSV = pluto_grid_export.PlutoGridExport.exportCSV(stateManager);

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
}
