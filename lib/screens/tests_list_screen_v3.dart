import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/test_booking_response.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/results_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/test_and_result_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:pluto_grid_export/pluto_grid_export.dart' as pluto_grid_export;

class TestListScreenV3 extends StatefulWidget {
  const TestListScreenV3({super.key});

  @override
  State<StatefulWidget> createState() => TestListScreenV3State();
}

class TestListScreenV3State extends State<TestListScreenV3> {
  late PlutoGridStateManager stateManager;

  final List<PlutoRow> rows = [];
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  final SharedPreferenceData _sharedPreferenceData = SharedPreferenceData();
  final TextEditingController _searchTextController = TextEditingController();
  int pageNumber = 1;
  TestBookingResponse? testBookingAPIResponse;
  late Future<TestBookingResponse> _futurePatientLsit;

  List<PlutoColumn> getColumns() {
    List<PlutoColumn> columns = [];
    int type = _sharedPreferenceData
        .getRoleCode(); //1=Admin, 2=Doctor, 3=Lab Technition

    columns.add(getPlutoColumn("UHID", "4", PlutoColumnType.text()));

    columns.add(getPlutoColumn(
        "Registration Date",
        "2",
        PlutoColumnType.date(
            format: "dd MMM yy, hh:mm a", headerFormat: "dd-MM-yy"),
        sort: PlutoColumnSort.descending));

    columns.add(getPlutoColumn(
        "Received Date",
        "10",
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

    columns.add(getPlutoColumn(type == 3 ? "Result vs Total" : "Auth vs Total",
        "3", PlutoColumnType.text(),
        columnWidth: 150));

    // columns
    //     .add(getProgressPlutoColumn("Tests Done", "8", PlutoColumnType.text()));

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
        String regTypeText = rendererContext.cell.value;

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

  Map<String, PlutoCell> getCellsForPatient(Patient patient) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    int roleType =
        _sharedPreferenceData.getRoleCode(); //1=Admin,2=Doctor,3 Lab Technition

    patient.calcuale();

    cells.putIfAbsent("2", () => getCell("2", patient.getDateTime()));

    cells.putIfAbsent("10", () => getCell("10", patient.getReceiveDateTime()));

    cells.putIfAbsent("4", () => getCell("4", patient.opdIpd));
    cells.putIfAbsent(
        "5", () => getCell("5", "${patient.firstName!} ${patient.lastName!}"));
    cells.putIfAbsent("6", () => getCell("6", patient.gender));
    cells.putIfAbsent(
        "7",
        () =>
            getCell("7", Commonfunctions.instance.getAgeRelative(patient.dob)));
    cells.putIfAbsent("9", () => getCell("9", patient.registrationTypeName));
    cells.putIfAbsent(
        "3",
        () => getCell(
            "3",
            roleType == 3
                ? "${patient.totalReportResult!} / ${patient.totalTest}"
                : "${patient.authorizedResult!} / ${patient.totalTest}"));
    // cells.putIfAbsent(
    //     "8", () => getCell("8", "${patient.getTestPerformedProgress()}"));

    cells.putIfAbsent("id", () => getCell("8", patient));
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
    _futurePatientLsit = _fetchPatientListFromAPI();
  }

  void getTodayFromDate() {
    DateTime today = DateTime.now().subtract(const Duration(days: 7));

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

  Future<TestBookingResponse> _fetchPatientListFromAPI({int? page}) async {
    final response = await APIManager().getBookingsNew(
      fromDateLong!.millisecondsSinceEpoch,
      toDateLong!.millisecondsSinceEpoch,
      page ?? pageNumber,
      _searchTextController.text.trim(),
    );
    setState(() {
      testBookingAPIResponse = response;
    });
    return response;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 9.0, bottom: 3, right: 9),
      child: Container(
          height: UIHelper.getInnerScreenHeight(context),
          decoration: const BoxDecoration(
            color: Color.fromARGB(128, 33, 47, 60),
            borderRadius: BorderRadius.all(
              Radius.circular(9),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(9.0),
            child: buildScreen(),
          )),
    );
  }

  Widget buildScreen() {
    return Column(
      children: [
        filterAndRefresh(),
        const SizedBox(
          height: 10,
        ),
        Expanded(
            child: FutureBuilder<TestBookingResponse>(
          future: _futurePatientLsit,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              // return const Center(
              //   child: CircularProgressIndicator(),
              // );
              return const Center(
                child: SpinKitCubeGrid(
                  color: Colors.white,
                  size: 32,
                ),
              );
            } else if (snapshot.hasError) {
              return const Center(
                child: Text(
                  "Unable to load list. Please try again",
                  style: TextStyle(color: Colors.red),
                ),
              );
            } else if (!snapshot.hasData ||
                snapshot.data!.patientList == null ||
                snapshot.data!.patientList!.isEmpty) {
              return Center(
                child: Text(
                  "Patients not found in selected date range From: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(fromDateLong!.millisecondsSinceEpoch)} To: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(toDateLong!.millisecondsSinceEpoch)}",
                  style: const TextStyle(color: Colors.white),
                ),
              );
            } else {
              final data = snapshot.data!;
              testBookingAPIResponse = data;
              return getPlutoPatientTableView(data);
            }
          },
        )),
      ],
    );
  }

  Widget getPlutoPatientTableView(TestBookingResponse testBookingResponse) {
    return PlutoGrid(
      mode: PlutoGridMode.select,
      columns: getColumns(),
      rows: rows,
      onLoaded: (PlutoGridOnLoadedEvent event) {
        event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
        stateManager = event.stateManager;
        stateManager.setShowColumnFilter(true);
      },
      onSelected: (event) async {
        await TestAndResultStore().getBox().clear();
        Patient patient = event.row!.cells["id"]!.value;
        var id = patient.bookingId!;
        print("Booking id " + id);
        // ignore: use_build_context_synchronously
        showDialog(
            context: context,
            builder: (context) => Dialog(
                  child: ResultsScreen(
                    patient: patient,
                  ),
                )).then((value) {
          setState(() {});
        });
      },
      onChanged: (PlutoGridOnChangedEvent event) {
        print(event);
      },
      rowColorCallback: (rowColorContext) {
        Patient patient = rowColorContext.row.cells["id"]?.value;
        if (SharedPreferenceData().getRoleCode() == LisConstants.doctor ||
            SharedPreferenceData().getRoleCode() == LisConstants.admin) {
          return Commonfunctions.instance.getTableRowColorforDoctor(patient);
        } else {
          return Commonfunctions.instance.getTableRowColorforLT(patient);
        }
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
          pageSizeToMove: 1,
          fetch: fetch,
          stateManager: stateManager,
        );
      },
    );
  }

  Future<PlutoLazyPaginationResponse> fetch(
    PlutoLazyPaginationRequest request,
  ) async {
    pageNumber = request.page;

    final response = await _fetchPatientListFromAPI(page: pageNumber);

    List<PlutoRow> fakeFetchedRows = [];

    if (response.statusCode == 1 && response.patientList != null) {
      fakeFetchedRows = response.patientList!
          .map((e) => PlutoRow(cells: getCellsForPatient(e)))
          .toList();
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
      totalPage: testBookingAPIResponse!.totalPages!,
      rows: tempList,
    ));
  }

  void _defaultExportGridAsCSVCompatibleWithExcel() async {
    // Append the formatted date and time to the title
    DateTime now = DateTime.now();
    String formattedDateTime = "${now.hour}_${now.minute}";
    String title = "patient_${fromDate}_${toDate}_$formattedDateTime";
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
        context, "Patient Exported successfully, Please check downloads");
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
                        // if (date != null) {
                        //   final fromDateWithoutTime =
                        //       DateTime(date.year, date.month, date.day);

                        //   if (toDateLong != null &&
                        //           toDateLong!.isAfter(fromDateWithoutTime) ||
                        //       toDateLong!
                        //           .isAtSameMomentAs(fromDateWithoutTime)) {
                        //     fromDate =
                        //         "${date.day} - ${date.month} - ${date.year}";

                        //     fromDateLong = fromDateWithoutTime;
                        //     pageNumber = 1;
                        //     _futurePatientLsit = _fetchPatientListFromAPI();
                        //   } else {
                        //     Commonfunctions.instance.showDialogOk(context,
                        //         "From date should be before or equal to toDate");
                        //   }
                        // }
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
                              firstDate: DateTime(1900),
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
                          //   pageNumber = 1;
                          //   _futurePatientLsit = _fetchPatientListFromAPI();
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
            searchByUHID(),
            const SizedBox(
              width: 16,
            ),
            SizedBox(
              height: 35,
              child: ElevatedButton(
                style: LisStyles.selectedButtonStyle,
                child: const Text(
                  'Refresh',
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                onPressed: () {
                  _futurePatientLsit = _fetchPatientListFromAPI();
                },
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              style: LisStyles.submitButtonStyleGreen,
              onPressed: () {
                if (rows.isEmpty) {
                  Commonfunctions.instance
                      .showDialogOk(context, "No patient found to export");
                }
                {
                  _defaultExportGridAsCSVCompatibleWithExcel();
                }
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
          ],
        ),
      ),
    );
  }

  Widget searchByUHID() {
    return Row(
      children: [
        SizedBox(
          width: 250,
          height: 35,
          child: TextField(
            onChanged: (value) {},
            maxLength: 20,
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
                      _futurePatientLsit = _fetchPatientListFromAPI();
                    });
                  },
                  icon: const Icon(
                    Icons.clear,
                    color: Colors.white60,
                  )),
              hintText: "Search by UHID",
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
                    .showDialogOk(context, "Please enter UHID");
              } else {
                pageNumber = 1;
                _futurePatientLsit = _fetchPatientListFromAPI();
              }
            },
          ),
        ),
      ],
    );
  }
}
