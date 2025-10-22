import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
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

class WorklistPatientScreen extends StatefulWidget {
  final String barcode;
  final String crmId;
  final int fromDate;
  final int toDate;
  final String testName;
  final String centerName;
  const WorklistPatientScreen(
      {super.key,
      required this.barcode,
      required this.crmId,
      required this.fromDate,
      required this.toDate,
      required this.testName,
      required this.centerName});

  @override
  State<WorklistPatientScreen> createState() => _WorklistPatientScreenState();
}

class _WorklistPatientScreenState extends State<WorklistPatientScreen> {
  final List<PlutoColumn> columns = [];
  final List<PlutoRow> rows = [];
  late PlutoGridStateManager stateManagerPatientList;
  TestBookingResponse? testBookingResponse;

  List<PlutoColumn> getColumns() {
    List<PlutoColumn> columns = [];

    columns.add(getPlutoColumn(
        "S No", "11", PlutoColumnType.number(negative: false, format: "#"),
        columnWidth: 80));

    columns.add(getPlutoColumn("UHID", "4", PlutoColumnType.text()));

    columns.add(getPlutoColumn("Barcode", "1", PlutoColumnType.text()));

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
        SharedPreferenceData().getRoleCode() == LisConstants.labTechnician
            ? "Result vs Total"
            : "Auth vs Total",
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

  Map<String, PlutoCell> getCellsForPatient(Patient patient, int sNo) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    patient.calcuale();

    cells.putIfAbsent("11", () => getCell("11", sNo));

    cells.putIfAbsent("2", () => getCell("2", patient.getDateTime()));

    cells.putIfAbsent("10", () => getCell("10", patient.getReceiveDateTime()));
    //Add barcode after api change
    cells.putIfAbsent(
        "1", () => getCell("1", handleNullString(patient.barcode)));

    cells.putIfAbsent("4", () => getCell("4", patient.opdIpd));
    cells.putIfAbsent(
        "5", () => getCell("5", "${patient.firstName!} ${patient.lastName!}"));
    cells.putIfAbsent("6", () => getCell("6", patient.gender));
    cells.putIfAbsent("7", () => getCell("7", "${patient.age} yrs"));
    cells.putIfAbsent("9", () => getCell("9", patient.registrationTypeName));
    cells.putIfAbsent(
        "3",
        () => getCell(
            "3",
            SharedPreferenceData().getRoleCode() == 3
                ? "${patient.totalReportResult ?? 0} / ${patient.totalTest ?? 0}"
                : "${patient.authorizedResult ?? 0} / ${patient.totalTest ?? 0}"));
    // cells.putIfAbsent(
    //     "8", () => getCell("8", "${patient.getTestPerformedProgress()}"));
    cells.putIfAbsent("id", () => getCell("8", patient));
    return cells;
  }

  String handleNullString(String? inputString) {
    return inputString ?? "";
  }

  PlutoCell getCell(
    String key,
    dynamic value,
  ) {
    return PlutoCell(value: value);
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
                      Text(
                        "Patient List - ${widget.testName}",
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(
                        width: 16,
                      ),
                      Text(
                        "Center Name - ${getCenterNameString(widget.centerName)}",
                        style: const TextStyle(color: Colors.white),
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
                      ),
                      const SizedBox(
                        width: 20,
                      ),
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
                  const Divider(
                    height: .1,
                    color: Colors.white30,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  FutureBuilder(
                      future: APIManager().getPatientListByBarcodeAPI(
                          widget.barcode,
                          widget.crmId,
                          widget.fromDate,
                          widget.toDate,
                          widget.centerName),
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
                                  'Worklist details not found: ${snapshot.error}'));
                        } else {
                          final data = snapshot.data;
                          testBookingResponse = data;
                          return Expanded(child: getPatientListWidget(data!));
                        }
                      })),
                ],
              ),
            )),
      ),
    );
  }

  String getCenterNameString(String centerName) {
    String centerString = "";
    if (centerName.isEmpty) {
      centerString = "All Center";
    } else {
      centerString = widget.centerName;
    }
    return centerString;
  }

  void _defaultExportGridAsCSVCompatibleWithExcel() async {
    DateTime now = DateTime.now();
    String formattedDateTime =
        "${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}_${now.second}";

    // Append the formatted date and time to the title
    String title = "Patient_$formattedDateTime";
    var exportCSV =
        pluto_grid_export.PlutoGridExport.exportCSV(stateManagerPatientList);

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

  Widget getPatientListWidget(TestBookingResponse workListModel) {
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
        rows: buildRows(),
        onLoaded: (PlutoGridOnLoadedEvent event) {
          event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
          stateManagerPatientList = event.stateManager;
          stateManagerPatientList.setShowColumnFilter(true);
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
      );
    }
  }

  List<PlutoRow> buildRows() {
    List<PlutoRow> rows = [];

    int sNo = 1;

    // if (testBookingResponse!.statusCode == 1 &&
    //     testBookingResponse!.patientList != null) {
    //   rows = testBookingResponse!.patientList!
    //       .map((e) => PlutoRow(cells: getCellsForPatient(e)))
    //       .toList();
    // }

    if (testBookingResponse!.statusCode == 1 &&
        testBookingResponse!.patientList != null) {
      rows = testBookingResponse!.patientList!.map((e) {
        final cells = getCellsForPatient(e, sNo);
        sNo++; // Increment sNo after creating cells
        return PlutoRow(cells: cells);
      }).toList();
    }

    return rows;
  }
}
