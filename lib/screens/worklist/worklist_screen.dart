import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/center_name_model.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/test_details_model.dart';
import 'package:lis_desktop_app/models/worklist_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/reports/summary_report_screen.dart';
import 'package:lis_desktop_app/screens/results_screen.dart';
import 'package:lis_desktop_app/screens/worklist/worklist_patient_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/test_and_result_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:toggle_switch/toggle_switch.dart';
import 'package:pluto_grid_export/pluto_grid_export.dart' as pluto_grid_export;

class WorkListScreen extends StatefulWidget {
  const WorkListScreen({super.key});

  @override
  State<WorkListScreen> createState() => _WorkListScreenState();
}

class _WorkListScreenState extends State<WorkListScreen>
    with SingleTickerProviderStateMixin {
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  final SharedPreferenceData _sharedPreferenceData = SharedPreferenceData();
  final TextEditingController _searchTextController = TextEditingController();
  // bool isSearchFromBarcode = false;

  Future<WorkListModel>? workListDataModel;
  WorkListModel? workListModel;
  int initialTabIndex = 0;

  late final PlutoGridStateManager stateManagerforTest;
  late final PlutoGridStateManager stateManagerForPatient;

  final List<PlutoColumn> columns = [];
  final List<PlutoRow> rows = [];
  late Future worklistFuture;

  String selectedCenterName = "All Center";
  late Future<CenterNameModel> getCenterNameList;

  List<PlutoColumn> getColumns() {
    List<PlutoColumn> columns = [];
    int userType = _sharedPreferenceData
        .getRoleCode(); //1=Admin, 2=Doctor, 3=Lab Technition

    columns.add(getPlutoColumn("Patient ID", "4", PlutoColumnType.text()));

    columns.add(getPlutoColumn(
        "Date",
        "2",
        PlutoColumnType.date(
            format: "dd MMM yy, hh:mm a", headerFormat: "dd-MM-yy"),
        sort: PlutoColumnSort.descending));

    columns.add(
        getPlutoColumn("Name", "5", PlutoColumnType.text(), columnWidth: 300));

    columns.add(getPlutoColumn("Gender", "6", PlutoColumnType.text(),
        columnWidth: 100));

    columns.add(
        getPlutoColumn("Age", "7", PlutoColumnType.text(), columnWidth: 100));

    columns.add(
        getPlutoColumn("Type", "9", PlutoColumnType.text(), columnWidth: 110));

    columns.add(getPlutoColumn(
        userType == 3 ? "Result vs Total" : "Auth vs Total",
        "3",
        PlutoColumnType.text(),
        columnWidth: 150));

    columns
        .add(getProgressPlutoColumn("Tests Done", "8", PlutoColumnType.text()));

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

  List<PlutoColumn> getColumnsForTest() {
    List<PlutoColumn> columns = [];
    int type = _sharedPreferenceData.getRoleCode();

    columns.add(getPlutoColumn(
      "S No",
      "1",
      PlutoColumnType.text(),
      columnWidth: 100,
    ));

    columns.add(getPlutoColumn("Test Name", "3", PlutoColumnType.text()));

    columns.add(getPlutoColumn(type == 3 ? "Total Test" : "To Authorize", "9",
        PlutoColumnType.text()));

    columns.add(getPlutoColumn(
        type == 3 ? "Total Pending" : "Pending", "10", PlutoColumnType.text()));

    columns.add(getPlutoColumn(type == 3 ? "Total Result" : "Authorized", "11",
        PlutoColumnType.text()));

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

  PlutoColumn getProgressPlutoColumn(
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
        var cellValue = double.tryParse(rendererContext.cell.value.toString());

        cellValue ?? 0;

        return LinearProgressIndicator(
            backgroundColor: Colors.white10,
            color: Colors.amber.shade200,
            minHeight: 7,
            value: cellValue);
      },
    );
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
        String regTypeText = rendererContext.cell.value.toString();

        if (regTypeText.toLowerCase() == 'emergency') {
          textColor = Colors.red;
        }

        return Text(
          rendererContext.cell.value.toString(),
          style: TextStyle(
            color: textColor,
          ),
        );
      },
    );
  }

  Map<String, PlutoCell> getCellsForPatient(Patient patient) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};
    int userType = _sharedPreferenceData
        .getRoleCode(); //1=Admin, 2=Doctor, 3=Lab Technition

    patient.calcuale();

    cells.putIfAbsent("2", () => getCell("2", patient.getDateTime()));

    cells.putIfAbsent("4",
        () => getCell("4", ResultsUtility.fixNullString(patient.patientId)));
    cells.putIfAbsent(
        "5", () => getCell("5", "${patient.firstName} ${patient.lastName}"));
    cells.putIfAbsent(
        "6", () => getCell("6", ResultsUtility.fixNullString(patient.gender)));
    cells.putIfAbsent(
        "7",
        () =>
            getCell("7", Commonfunctions.instance.getAgeRelative(patient.dob)));
    cells.putIfAbsent(
        "9",
        () => getCell(
            "9", ResultsUtility.fixNullString(patient.registrationTypeName)));
    cells.putIfAbsent(
        "3",
        () => getCell(
            "3",
            userType == 3
                ? "${patient.totalReportResult ?? 0} / ${patient.totalTest ?? 0}"
                : "${patient.authorizedResult ?? 0} / ${patient.totalTest ?? 0}"));
    cells.putIfAbsent(
        "8", () => getCell("8", "${patient.getTestPerformedProgress()}"));
    cells.putIfAbsent("id", () => getCell("8", patient));
    return cells;
  }

  Map<String, PlutoCell> getCellsForTest(
      int serialNo, TestDetails testDetails) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    cells.putIfAbsent("1", () => getCell("1", serialNo.toString()));
    cells.putIfAbsent("3",
        () => getCell("3", ResultsUtility.fixNullString(testDetails.testName)));
    cells.putIfAbsent("9", () => getCell("9", testDetails.totalCount ?? 0));
    cells.putIfAbsent("10", () => getCell("10", testDetails.pendingCount ?? 0));
    cells.putIfAbsent("11", () => getCell("11", testDetails.resultCount ?? 0));
    cells.putIfAbsent("id", () => getCell("8", testDetails));

    return cells;
  }

  PlutoCell getCell(
    String key,
    dynamic value,
  ) {
    return PlutoCell(value: value);
  }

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
    return Padding(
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
                filterAndRefresh(),
                const SizedBox(height: 10),
                FutureBuilder(
                    future: APIManager().getWorkListAPICall(
                        fromDateLong!.millisecondsSinceEpoch,
                        toDateLong!.millisecondsSinceEpoch,
                        _searchTextController.text.trim(),
                        selectedCenterName),
                    builder: ((context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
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
                                'Worklist details not found: ${snapshot.error}'));
                      } else {
                        final data = snapshot.data;
                        workListModel = data;
                        return _buildScreen(data!);
                      }
                    }))
              ],
            ),
          )),
    );
  }

  Widget _buildScreen(WorkListModel workListModel) {
    int type = _sharedPreferenceData
        .getRoleCode(); //1=Admin, 2=Doctor, 3=Lab Technition
    if (type == 3) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _getCountWidget(workListModel.totalOPD!, "OPD"),
              _getCountWidget(
                workListModel.totalIPD!,
                "IPD",
              ),
              _getCountWidget(workListModel.totalEmergency!, "EMERGENCY"),
              _getCountWidget(workListModel.testCount!, "Total Tests"),
              _getCountWidget(
                  workListModel.testPendingCount!, "Results Due Save"),
              _getCountWidget(workListModel.testResultCount!, "Tests Result"),
              _getCountWidget(workListModel.totalPatient!, "Total Patients"),
              _getCountWidget(
                  workListModel.patientPending!, "Patients Pending"),
              _getCountWidget(
                getResultPatients(
                    workListModel.totalPatient!, workListModel.patientPending!),
                "Patients Result",
              ),
            ],
          ),
          Expanded(child: getTestAndPatientList(workListModel)),
        ],
      );
    } else {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _getCountWidget(workListModel.totalOPD!, "OPD"),
              _getCountWidget(workListModel.totalIPD!, "IPD"),
              _getCountWidget(workListModel.totalEmergency!, "EMERGENCY"),
              _getCountWidget(workListModel.testCount!, "Tests Performed"),
              _getCountWidget(
                  workListModel.testPendingCount!, "Results Due Authorization"),
              // _getCountWidget(
              //     workListModel.testResultCount!, "Total Authorized Tests"),
              // _getCountWidget(workListModel.totalPatient!, "Total Patients"),
              // _getCountWidget(
              //     workListModel.patientPending!, "Not Authorized Patients"),
              _getCountWidget(
                  workListModel.patientPending!, "Patients Due Authorization"),

              _getCountWidget(
                getResultPatients(
                    workListModel.totalPatient!, workListModel.patientPending!),
                "Total Authorized Patients",
              ),
              //Need to uncomment once API will deploy
              _getCountWidget(workListModel.testNotSaveCount!, "Pending at LT")
            ],
          ),
          Expanded(child: getTestAndPatientList(workListModel)),
        ],
      );
    }
  }

  Widget _getCountWidget(int count, String label) {
    return SizedBox(
      height: 70,
      width: 100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              color: label == "EMERGENCY" ? Colors.red : Colors.amber,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: label == "EMERGENCY" ? Colors.red : Colors.amber,
            ),
          ),
        ],
      ),
    );
  }

  int getResultPatients(int totalPatient, int patientPending) {
    return totalPatient - patientPending;
  }

  void changeType(int index, WorkListModel workListModel) {
    initialTabIndex = index;

    setState(() {});

    //  if (initialTabIndex == 0) {
    //     stateManagerforTest.setShowColumnFilter(true);
    //   } else {
    //     stateManagerForPatient.setShowColumnFilter(true);
    //   }
    //getDataFromAPI();
  }

  Widget getTestAndPatientList(WorkListModel workListModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10.0, bottom: 10),
          child: Row(
            children: [
              ToggleSwitch(
                radiusStyle: true,
                cornerRadius: 10,
                minHeight: 40,
                totalSwitches: 2,
                borderWidth: 1,
                borderColor: const [
                  LisColor.backgroundColorDark,
                ],
                initialLabelIndex: initialTabIndex,
                minWidth: 170,
                labels: const ["TEST", "PATIENT"],
                activeBgColor: const [
                  LisColor.backgroundColorDark,
                ],
                inactiveBgColor: LisColor.backgroundColorLight,
                activeFgColor: LisColor.infoColor,
                inactiveFgColor: LisColor.colorWhite,
                onToggle: (index) => {changeType(index!, workListModel)},
              ),
              const Spacer(),
              ElevatedButton.icon(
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
              )
            ],
          ),
        ),
        Expanded(
            child: initialTabIndex == 1
                ? getPatientListWidget(workListModel)
                : getTestListWidget(workListModel))
      ],
    );
  }

  void _defaultExportGridAsCSVCompatibleWithExcel() async {
    DateTime now = DateTime.now();
    String formattedDateTime =
        "${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}_${now.second}";

    // Append the formatted date and time to the title
    String title = "Worksheet_$formattedDateTime";
    var exportCSV = pluto_grid_export.PlutoGridExport.exportCSV(
        initialTabIndex == 0 ? stateManagerforTest : stateManagerForPatient);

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
        context, "Worksheet Exported successfully, Please check downloads");
  }

  String concatenateStrings(List<String> stringArray) {
    return stringArray.join(', ');
  }

  Widget getTestListWidget(WorkListModel workListModel) {
    if (workListModel.testDetails!.isEmpty) {
      return const Center(
          child: Text(
        "No test found in selected date range",
        style: TextStyle(color: LisColor.colorWhite),
      ));
    } else {
      return PlutoGrid(
        mode: PlutoGridMode.select,
        columns: getColumnsForTest(),
        rows: rows,
        onLoaded: (PlutoGridOnLoadedEvent event) {
          event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
          stateManagerforTest = event.stateManager;
          stateManagerforTest.setShowColumnFilter(true);
        },
        onSelected: (event) {
          TestDetails testDetails = event.row!.cells["id"]!.value;
          String crmId = testDetails.crmId.toString();
          print("CRM ID " + crmId);
          showDialog(
              context: context,
              builder: (context) => Dialog(
                    child: WorklistPatientScreen(
                      barcode: _searchTextController.text.trim(),
                      crmId: crmId,
                      fromDate: fromDateLong!.millisecondsSinceEpoch,
                      toDate: toDateLong!.millisecondsSinceEpoch,
                      testName: testDetails.testName.toString(),
                      centerName: selectedCenterName == "All Center"
                          ? selectedCenterName = ""
                          : selectedCenterName,
                    ),
                  )).then((value) {});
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
            fetch: fetchTestList,
            stateManager: stateManager,
          );
        },
      );
    }
  }

  Widget getPatientListWidget(WorkListModel workListModel) {
    if (workListModel.patientList!.isEmpty) {
      return const Center(
          child: Text(
        "No patient found in selected date range",
        style: TextStyle(color: LisColor.colorWhite),
      ));
    } else {
      return PlutoGrid(
        mode: PlutoGridMode.select,
        columns: getColumns(),
        rows: rows,
        onLoaded: (PlutoGridOnLoadedEvent event) {
          event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
          stateManagerForPatient = event.stateManager;
          stateManagerForPatient.setShowColumnFilter(true);
        },
        onSelected: (event) async {
          await TestAndResultStore().getBox().clear();
          Patient patient = event.row!.cells["id"]!.value;
          var id = patient.bookingId!;
          print("Booking id " + id);
          showDialog(
              context: context,
              builder: (context) => Dialog(
                    child: ResultsScreen(
                      patient: patient,
                    ),
                  )).then((value) {
            // setState(() {});
          });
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
        createFooter: (stateManagerPatient) {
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
            fetch: fetch,
            stateManager: stateManagerPatient,
          );
        },
      );
    }
  }

  Future<PlutoLazyPaginationResponse> fetch(
    PlutoLazyPaginationRequest request,
  ) async {
    List<PlutoRow> fakeFetchedRows = [];

    if (workListModel!.statusCode == 1 && workListModel!.patientList != null) {
      fakeFetchedRows = workListModel!.patientList!
          .map((e) => PlutoRow(cells: getCellsForPatient(e)))
          .toList();
    }

    List<PlutoRow> tempList = fakeFetchedRows;

    if (request.filterRows.isNotEmpty) {
      final filter = FilterHelper.convertRowsToFilter(
        request.filterRows,
        stateManagerForPatient.refColumns,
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

  Future<PlutoLazyPaginationResponse> fetchTestList(
    PlutoLazyPaginationRequest request,
  ) async {
    List<PlutoRow> fakeFetchedRows = [];

    if (workListModel!.statusCode == 1 && workListModel!.testDetails != null) {
      fakeFetchedRows =
          workListModel!.testDetails!.asMap().entries.map((entry) {
        int index = entry.key;
        TestDetails testDetails = entry.value;
        Map<String, PlutoCell> cells = getCellsForTest(index + 1, testDetails);
        return PlutoRow(cells: cells);
      }).toList();
    }

    List<PlutoRow> tempList = fakeFetchedRows;

    if (request.filterRows.isNotEmpty) {
      final filter = FilterHelper.convertRowsToFilter(
        request.filterRows,
        stateManagerforTest.refColumns,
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
                            fromDate =
                                "${date.day} - ${date.month} - ${date.year}";

                            fromDateLong = fromDateWithoutTime;
                            setState(() {});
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
                            toDate =
                                "${date.day} - ${date.month} - ${date.year}";

                            toDateLong = toDateWithoutTime;
                            setState(() {});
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
            const SizedBox(width: 16),
            searchBarcode(),
            const Spacer(),
            SizedBox(
              height: 35,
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
            const SizedBox(
              width: 10,
            ),
            SizedBox(
              height: 35,
              child: ElevatedButton(
                style: LisStyles.selectedButtonStyle,
                child: const Text(
                  'Summary Report',
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                onPressed: () {
                  showDialog(
                      context: context,
                      builder: (context) => const Dialog(
                            child: ReportScreen(),
                          )).then((value) {
                    //setState(() {});
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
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

  Widget getCenterWidget(Set<String> centerName) {
    centerName.add("All Center");
    return SizedBox(
      width: 200,
      height: 35,
      child: DropdownButtonFormField<String>(
        value: "All Center",
        decoration: LisStyles.dropDownWhiteButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items: centerName.map<DropdownMenuItem<String>>((String value) {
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
              selectedCenterName = "All Center";
            } else {
              selectedCenterName = value!;
            }
          });
        },
      ),
    );
  }

  callWorkListApi(int fromDate, int toDate) {
    setState(() {});
  }

  Widget searchBarcode() {
    return Row(
      children: [
        SizedBox(
          width: 255,
          height: 35,
          child: TextField(
            onChanged: (value) {},
            maxLength: 10,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly
            ],
            controller: _searchTextController,
            textAlignVertical: TextAlignVertical.center,
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              prefixIcon: const Icon(
                Icons.search,
                color: Colors.white60,
              ),
              suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _searchTextController.clear();
                      //isSearchFromBarcode = false;
                    });
                  },
                  icon: const Icon(
                    Icons.clear,
                    color: Colors.white60,
                  )),
              hintText: "Search by barcode",
              hintStyle: const TextStyle(color: Colors.white60),
              enabledBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
                borderSide: BorderSide(
                  color: Colors.white60,
                ),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                borderSide: BorderSide(
                  color: Colors.blueAccent,
                ),
              ),
              counterText: "",
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        SizedBox(
          height: 35,
          child: ElevatedButton(
            style: LisStyles.selectedButtonStyle,
            child: const Text(
              'Search',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              if (_searchTextController.text.isEmpty) {
                Commonfunctions.instance
                    .showDialogOk(context, "Please enter barcode");
              } else if (_searchTextController.text.isNotEmpty &&
                  _searchTextController.text.length < 10) {
                Commonfunctions.instance.showDialogOk(
                    context, "Please enter 10 digit valid barcode");
              } else {
                setState(() {});
                //barcodeSearchAPICall();
              }
            },
          ),
        ),
      ],
    );
  }
}
