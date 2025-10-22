import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/center_name_model.dart';
import 'package:lis_desktop_app/models/profile_report_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/reports/histo_cyto_summary.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:pluto_grid_export/pluto_grid_export.dart' as pluto_grid_export;

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  String selectedCenterName = "";
  String selectedBookingType = "All";
  late Future<CenterNameModel> getCenterNameList;
  ProfileReportModel? reportListModel;
  late final PlutoGridStateManager stateManager;
  final List<PlutoRow> rows = [];

  @override
  void initState() {
    super.initState();
    getTodayFromDate();
    getTodayToDate();
    getCenterName();
  }

  void getCenterName() {
    getCenterNameList = APIManager().getCenterNameListAPI();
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
                        "Summary Report",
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
                      future: APIManager().getProfileReportListAPI(
                          selectedCenterName,
                          fromDateLong!.millisecondsSinceEpoch,
                          toDateLong!.millisecondsSinceEpoch,
                          selectedBookingType),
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
                          reportListModel = data;
                          return Expanded(child: getReportListWidget(data!));
                        }
                      }))
                ],
              ),
            )),
      ),
    );
  }

  Widget getReportListWidget(ProfileReportModel reportModel) {
    if (reportModel.profileReportList!.isEmpty) {
      return const Center(
          child: Text(
        "No report found in selected date range and booking center",
        style: TextStyle(color: LisColor.colorWhite),
      ));
    } else {
      return PlutoGrid(
        mode: PlutoGridMode.select,
        columns: getColumnsForTest(),
        rows: rows,
        onLoaded: (PlutoGridOnLoadedEvent event) {
          event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
          stateManager = event.stateManager;
          stateManager.setShowColumnFilter(true);
        },
        onSelected: (event) {
          //TestDetails testDetails = event.row!.cells["id"]!.value;
          //String crmId = testDetails.crmId.toString();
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
        createFooter: (stateManager) {
          return PlutoLazyPagination(
            // Determine the first page.
            // Default is 1.
            initialPage: 1,

            // First call the fetch function to determine whether to load the page.
            // Default is true.
            initialFetch: true,

            // Decide whether sorting will be handled by the server.
            // If false, handle sorting on the client side.
            // Default is true.
            fetchWithSorting: true,

            // Decide whether filtering is handled by the server.
            // If false, handle filtering on the client side.
            // Default is true.
            fetchWithFiltering: true,

            // Determines the page size to move to the previous and next page buttons.
            // Default value is null. In this case,
            // it moves as many as the number of page buttons visible on the screen.
            pageSizeToMove: null,
            fetch: fetchList,
            stateManager: stateManager,
          );
        },
      );
    }
  }

  Future<PlutoLazyPaginationResponse> fetchList(
    PlutoLazyPaginationRequest request,
  ) async {
    List<PlutoRow> fakeFetchedRows = [];

    if (reportListModel!.statusCode == 1 &&
        reportListModel!.profileReportList != null) {
      fakeFetchedRows =
          reportListModel!.profileReportList!.asMap().entries.map((entry) {
        int index = entry.key;
        ProfileReportList profileReportList = entry.value;
        Map<String, PlutoCell> cells =
            getCellsForTest(index + 1, profileReportList);
        return PlutoRow(cells: cells);
      }).toList();
    }

    List<PlutoRow> tempList = fakeFetchedRows;

    if (request.filterRows.isNotEmpty) {
      final filter = FilterHelper.convertRowsToFilter(
        request.filterRows,
        stateManager.refColumns,
      );

      tempList = fakeFetchedRows.where(filter!).toList();
    }

    if (request.sortColumn != null && !request.sortColumn!.sort.isNone) {
      tempList = [...tempList];

      tempList.sort((a, b) {
        final sortA = request.sortColumn!.sort.isAscending ? a : b;
        final sortB = request.sortColumn!.sort.isAscending ? b : a;

        return request.sortColumn!.type.compare(
          sortA.cells[request.sortColumn!.field]!.valueForSorting,
          sortB.cells[request.sortColumn!.field]!.valueForSorting,
        );
      });
    }

    return Future.value(PlutoLazyPaginationResponse(
      totalPage: 1,
      rows: tempList,
    ));
  }

  List<PlutoColumn> getColumnsForTest() {
    List<PlutoColumn> columns = [];

    columns.add(getPlutoColumn(
      "S No",
      "1",
      PlutoColumnType.text(),
      columnWidth: 100,
    ));

    columns.add(getPlutoColumn("Center Name", "2", PlutoColumnType.text()));

    // columns.add(getPlutoColumn("Date", "3",
    //     PlutoColumnType.date(format: "dd MMM yyyy", headerFormat: "dd-MM-yy")));

    columns.add(getPlutoColumn("Test Name", "5", PlutoColumnType.text()));

    columns.add(getPlutoColumn("Test Performed", "6", PlutoColumnType.text()));

    // columns.add(getPlutoColumn("Saved Test", "7", PlutoColumnType.text()));

    // columns.add(getPlutoColumn("Authorized", "8", PlutoColumnType.text()));

    // columns.add(getPlutoColumn("Not Authorized", "9", PlutoColumnType.text()));

    return columns;
  }

  Map<String, PlutoCell> getCellsForTest(
      int serialNo, ProfileReportList testDetails) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    cells.putIfAbsent("1", () => getCell("1", serialNo.toString()));
    cells.putIfAbsent(
        "2",
        () =>
            getCell("2", ResultsUtility.fixNullString(testDetails.centerName)));
    // cells.putIfAbsent("3", () => getCell("3", testDetails.getDateTime()));
    cells.putIfAbsent("4", () => getCell("4", 0));
    cells.putIfAbsent("5", () => getCell("5", testDetails.profileName ?? 0));
    cells.putIfAbsent("6", () => getCell("6", testDetails.totalProfileCount));
    // cells.putIfAbsent(
    //     "7", () => getCell("7", testDetails.totalProfileResultCount));
    // cells.putIfAbsent(
    //     "8", () => getCell("8", testDetails.totalProfileAuthorizedCount));

    // cells.putIfAbsent(
    //     "9",
    //     () => getCell(
    //         "9",
    //         testDetails.totalProfileCount! -
    //             testDetails.totalProfileAuthorizedCount!));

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
                        firstDate: DateTime(2020),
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
                              firstDate: DateTime(2020),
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
            const SizedBox(
              width: 16,
            ),
            workSheetFilterByDesk(),
            const SizedBox(
              width: 16,
            ),
            getBookingTypeWidget(),
            const Spacer(),
            Row(
              children: [
                SizedBox(
                  height: 30,
                  child: ElevatedButton.icon(
                    style: LisStyles.selectedButtonStyle,
                    onPressed: () {
                      showDialog(
                          context: context,
                          builder: (context) => const Dialog(
                                child: HistoCytoSummaryScreen(),
                              )).then((value) {});
                    },
                    icon: const Icon(
                      Icons.arrow_downward,
                      color: LisColor.colorWhite,
                      size: 16,
                    ), // Add your desired icon here
                    label: const Text(
                      "Histo Cyto Summary",
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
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
                  width: 8,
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
    //DateTime now = DateTime.now();
    // String formattedDateTime =
    //     "${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}_${now.second}";

    String formattedDateTime =
        "${fromDateLong!.year}_${fromDateLong!.month}_${fromDateLong!.day} to ${toDateLong!.year}_${toDateLong!.month}_${toDateLong!.day}";

    // Append the formatted date and time to the title
    String title = "TestReport_$formattedDateTime";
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

  Widget workSheetFilterByDesk() {
    return FutureBuilder(
        future: getCenterNameList,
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
            return Center(child: Text('Center not found: ${snapshot.error}'));
          } else {
            final data = snapshot.data;
            //if (data != null && data.centerName!.isNotEmpty) {
            return getCenterWidget(data!.centerName!.toSet());
            //}
          }
        }));
  }

  Widget getCenterWidget(Set<String> ListCenterName) {
    ListCenterName.add("All Center");
    List<String> sortedCenterName = ListCenterName.toList()
      ..sort((a, b) => a.compareTo(b));
    sortedCenterName.remove("All Center");
    sortedCenterName.insert(0, "All Center");
    return SizedBox(
      width: 280,
      height: 35,
      child: DropdownButtonFormField<String>(
        value: "All Center",
        decoration: LisStyles.dropDownWhiteButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items: sortedCenterName.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value.toString(),
              style: LisStyles.dropDownButtonMenuItemsTextStyle,
            ),
          );
        }).toList(),
        onChanged: (String? value) {
          setState(() {
            if (value == "All Center") {
              selectedCenterName = "";
            } else {
              selectedCenterName = value!;
            }
          });
        },
      ),
    );
  }

  Widget getBookingTypeWidget() {
    return SizedBox(
      width: 200,
      height: 35,
      child: DropdownButtonFormField<String>(
        value: "All",
        decoration: LisStyles.dropDownWhiteButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items:
            LisString.bookingType.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value.toString(),
              style: LisStyles.dropDownButtonMenuItemsTextStyle,
            ),
          );
        }).toList(),
        onChanged: (String? value) {
          setState(() {
            selectedBookingType = value!;
          });
        },
      ),
    );
  }
}
