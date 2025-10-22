import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/dashboard_test_list_response.dart';
import 'package:lis_desktop_app/models/test_details_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/worklist/worklist_patient_screen.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:pluto_grid_export/pluto_grid_export.dart' as pluto_grid_export;

class DashboardTestListWidget extends StatefulWidget {
  final int userType;
  final int fromDate;
  final int toDate;
  final String centerName;
  final String barcode;
  final Function onExportClick;
  const DashboardTestListWidget(
      {super.key,
      required this.userType,
      required this.fromDate,
      required this.toDate,
      required this.centerName,
      required this.barcode,
      required this.onExportClick});

  @override
  State<StatefulWidget> createState() => _DashboardTestListWidgetState();
}

class _DashboardTestListWidgetState extends State<DashboardTestListWidget> {
  late PlutoGridStateManager stateManagerTestsList;
  @override
  Widget build(Object context) {
    return FutureBuilder(
      future: APIManager().getDashboardTestsListV2(
          widget.fromDate, widget.toDate, widget.centerName, widget.barcode),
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
          if (snapshot.data!.testDetailsList == null ||
              snapshot.data!.testDetailsList!.isEmpty) {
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

  Widget getTable(DashboardTestListResponse response) {
    return Column(
      children: [
        Visibility(
          visible:
              Commonfunctions.instance.shouldShowExportButton(widget.fromDate),
          child: Align(
            alignment: Alignment.centerRight,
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
        ),
        const SizedBox(
          height: 5,
        ),
        Expanded(
          child: PlutoGrid(
            mode: PlutoGridMode.select,
            columns: getColumnsForTest(),
            rows: getRows(response),
            onLoaded: (PlutoGridOnLoadedEvent event) {
              event.stateManager.setSelectingMode(PlutoGridSelectingMode.none);
              stateManagerTestsList = event.stateManager;
              stateManagerTestsList.setShowColumnFilter(true);
            },
            onSelected: (event) {
              TestDetails testDetails = event.row!.cells["id"]!.value;
              String crmId = testDetails.crmId.toString();
              print("CRM ID " + crmId);
              showDialog(
                  context: context,
                  builder: (context) => Dialog(
                        child: WorklistPatientScreen(
                          barcode: widget.barcode,
                          crmId: crmId,
                          fromDate: widget.fromDate,
                          toDate: widget.toDate,
                          testName: testDetails.testName.toString(),
                          centerName: widget.centerName,
                        ),
                      )).then((value) {
                setState(() {});
              });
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

  void _defaultExportGridAsCSVCompatibleWithExcel() async {
    DateTime now = DateTime.now();
    String formattedDateTime =
        "${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}_${now.second}";

    // Append the formatted date and time to the title
    String title = "Worksheet_$formattedDateTime";
    var exportCSV =
        pluto_grid_export.PlutoGridExport.exportCSV(stateManagerTestsList);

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

  List<PlutoRow> getRows(DashboardTestListResponse response) {
    List<PlutoRow> rows = [];

    response.testDetailsList ??= [];

    var sno = 1;
    for (TestDetails td in response.testDetailsList!) {
      var row = PlutoRow(cells: getCellsForTest(sno, td));
      rows.add(row);
      sno += 1;
    }

    return rows;
  }

  PlutoCell getCell(
    String key,
    dynamic value,
  ) {
    return PlutoCell(value: value);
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

  List<PlutoColumn> getColumnsForTest() {
    List<PlutoColumn> columns = [];

    columns.add(getPlutoColumn(
      "S No",
      "1",
      PlutoColumnType.text(),
      columnWidth: 100,
    ));

    columns.add(getPlutoColumn("Test Name", "3", PlutoColumnType.text()));

    columns.add(getPlutoColumn(
        widget.userType == 3 ? "Total Test" : "To Authorize",
        "9",
        PlutoColumnType.text()));

    columns.add(getPlutoColumn(
        widget.userType == 3 ? "Total Pending" : "Pending",
        "10",
        PlutoColumnType.text()));

    columns.add(getPlutoColumn(
        widget.userType == 3 ? "Total Result" : "Authorized",
        "11",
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
}
