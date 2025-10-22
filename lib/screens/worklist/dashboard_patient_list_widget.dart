import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/dashboard_patient_list_response.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/result/result_bulk_authentication_screen.dart';
import 'package:lis_desktop_app/screens/results_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/test_and_result_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:pluto_grid_export/pluto_grid_export.dart' as pluto_grid_export;

class DashboardPatientListWidget extends StatefulWidget {
  final int userType;
  final int fromDate;
  final int toDate;
  final String centerName;
  final String barcode;
  final String patientType;
  const DashboardPatientListWidget(
      {super.key,
      required this.userType,
      required this.fromDate,
      required this.toDate,
      required this.centerName,
      required this.barcode,
      required this.patientType});

  @override
  State<DashboardPatientListWidget> createState() =>
      _DashboardPatientListWidgetState();
}

class _DashboardPatientListWidgetState
    extends State<DashboardPatientListWidget> {
  late PlutoGridStateManager stateManagerPatientsList;
  @override
  Widget build(BuildContext context) {
    return getPatientListWidget();
  }

  Widget getPatientListWidget() {
    return FutureBuilder(
      future: widget.patientType == "Authentication Pending"
          ? APIManager().getDashboardPatientsListV2(
              widget.fromDate, widget.toDate, widget.centerName, widget.barcode)
          : widget.patientType == "Final Authenticated"
              ? APIManager().getDashboardFinalPatientsListV2(widget.fromDate,
                  widget.toDate, widget.centerName, widget.barcode)
              : widget.patientType == "Provisional Authenticated"
                  ? APIManager().getDashboardProvisionalPatientsListV2(
                      widget.fromDate,
                      widget.toDate,
                      widget.centerName,
                      widget.barcode)
                  : APIManager().getDashboardPatientsListV2(widget.fromDate,
                      widget.toDate, widget.centerName, widget.barcode),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: SpinKitCubeGrid(
              color: Colors.white,
              size: 32,
            ),
          );
        }

        if (snapshot.hasData) {
          if (snapshot.data!.getBookingList == null ||
              snapshot.data!.getBookingList!.isEmpty) {
            return Center(
              child: Text(
                "Patients not found in selected date range From: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(widget.fromDate)} To: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(widget.toDate)}",
                style: const TextStyle(color: Colors.white),
              ),
            );
          } else {
            return getTable(snapshot.data!);
          }
          //return getTable(snapshot.data!);
        } else if (snapshot.hasError) {
          return const Text(
            "Unable to load list. Please try again",
            style: TextStyle(color: Colors.red),
          );
        }

        return const SpinKitCubeGrid(
          color: Colors.white,
          size: 32,
        );
      },
    );
  }

  List<PlutoRow> getRows(DashboardPatientListResponse response) {
    List<PlutoRow> rows = [];

    response.getBookingList ??= [];

    int sNo = 1;

    response.getBookingList!
        .sort((a, b) => b.bookingDate!.compareTo(a.bookingDate!));

    for (Patient pt in response.getBookingList!) {
      var row = PlutoRow(cells: getCellsForPatient(pt, sNo));
      rows.add(row);
      sNo = sNo + 1;
    }

    return rows;
  }

  PlutoCell getCell(
    String key,
    dynamic value,
  ) {
    return PlutoCell(value: value);
  }

  Map<String, PlutoCell> getCellsForPatient(Patient patient, int sNo) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};
    int userType = widget.userType;

    patient.calcuale();

    cells.putIfAbsent("1", () => getCell("1", sNo));

    cells.putIfAbsent("2", () => getCell("2", patient.getDateTime()));

    cells.putIfAbsent("10", () => getCell("10", patient.getReceiveDateTime()));

    cells.putIfAbsent(
        "4", () => getCell("4", ResultsUtility.fixNullString(patient.opdIpd)));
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
    cells.putIfAbsent("8", () => getCell("8", "${patient.centerName}"));
    cells.putIfAbsent("id", () => getCell("8", patient));
    return cells;
  }

  Widget getTable(DashboardPatientListResponse response) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Visibility(
              visible:
                  SharedPreferenceData().getRoleCode() == LisConstants.doctor &&
                      SharedPreferenceData().getUserType() == 1,
              child: ElevatedButton.icon(
                style: LisStyles.submitButtonStyleGreen,
                onPressed: () {
                  navigateToResultScreen();
                },
                icon: const Icon(
                  Icons.group,
                  color: LisColor.colorWhite,
                  size: 16,
                ), // Add your desired icon here
                label: const Text(
                  "Group Result",
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Visibility(
              visible: Commonfunctions.instance
                  .shouldShowExportButton(widget.fromDate),
              child: ElevatedButton.icon(
                style: LisStyles.submitButtonStyleGreen,
                onPressed: () {
                  exportPtientListGridAsCSVCompatibleWithExcel();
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
          ],
        ),
        const SizedBox(
          height: 5,
        ),
        Expanded(
          child: PlutoGrid(
            mode: PlutoGridMode.select,
            columns: getColumns(),
            rows: getRows(response),
            onLoaded: (PlutoGridOnLoadedEvent event) {
              event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
              stateManagerPatientsList = event.stateManager;
              stateManagerPatientsList.setShowColumnFilter(true);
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
            rowColorCallback: (rowColorContext) {
              Patient patient = rowColorContext.row.cells["id"]?.value;
              if (SharedPreferenceData().getRoleCode() == LisConstants.doctor ||
                  SharedPreferenceData().getRoleCode() == LisConstants.admin) {
                return Commonfunctions.instance
                    .getTableRowColorforDoctor(patient);
              } else {
                return Commonfunctions.instance.getTableRowColorforLT(patient);
              }
            },
            configuration: const PlutoGridConfiguration.dark(
                columnSize: PlutoGridColumnSizeConfig(
                    autoSizeMode: PlutoAutoSizeMode.none),
                style: PlutoGridStyleConfig.dark(
                    rowColor: LisColor.backgroundColorDark,
                    gridBackgroundColor: LisColor.backgroundColorDark),
                scrollbar: PlutoGridScrollbarConfig(
                    isAlwaysShown: true,
                    scrollbarThickness: 10,
                    scrollbarThicknessWhileDragging: 10,
                    onlyDraggingThumb: false)),
          ),
        ),
      ],
    );
  }

  void navigateToResultScreen() {
    List<PlutoRow> rows = stateManagerPatientsList.checkedRows;

    if (rows.isEmpty) {
      Commonfunctions.instance.showDialogOk(
          context, "Please select patient for bulk authentication");
      return;
    } else {
      getBulkAuthenticationPopupView();
    }
  }

  void getBulkAuthenticationPopupView() {
    List<String> checkedPatientList = [];
    List<PlutoRow> rows = stateManagerPatientsList.checkedRows;
    for (PlutoRow pr in rows) {
      Patient tar = pr.cells["id"]!.value;
      checkedPatientList.add(tar.bookingId.toString());
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ResultsBulkAuthenticationScreen(
          patientList: checkedPatientList,
        ),
      ),
    );
  }

  void exportPtientListGridAsCSVCompatibleWithExcel() async {
    DateTime now = DateTime.now();
    String formattedDateTime =
        "${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}_${now.second}";

    // Append the formatted date and time to the title
    String title = "Worksheet_$formattedDateTime";
    var exportCSV =
        pluto_grid_export.PlutoGridExport.exportCSV(stateManagerPatientsList);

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

  PlutoColumn getPlutoColumn(String title, String field, PlutoColumnType type,
      {double columnWidth = PlutoGridSettings.columnWidth,
      PlutoColumnSort sort = PlutoColumnSort.none,
      bool checkbox = false}) {
    return PlutoColumn(
      title: title,
      field: field,
      type: type,
      enableEditingMode: false,
      readOnly: true,
      sort: sort,
      width: columnWidth,
      enableRowChecked: checkbox,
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

  List<PlutoColumn> getColumns() {
    List<PlutoColumn> columns = [];
    int userType = widget.userType;

    columns.add(getPlutoColumn(
        "S No", "1", PlutoColumnType.number(negative: false, format: "#"),
        columnWidth: 80,
        checkbox: SharedPreferenceData().getRoleCode() == LisConstants.doctor &&
            SharedPreferenceData().getUserType() == 1));
    columns.add(getPlutoColumn("UHID", "4", PlutoColumnType.text()));

    columns.add(getPlutoColumn("Center Name", "8", PlutoColumnType.text()));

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

    columns.add(getPlutoColumn(
        userType == 3 ? "Result vs Total" : "Auth vs Total",
        "3",
        PlutoColumnType.text(),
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
}
