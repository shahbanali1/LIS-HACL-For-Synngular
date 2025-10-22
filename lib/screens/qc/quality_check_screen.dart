import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/equipment_model.dart';
import 'package:lis_desktop_app/models/quality_control_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/qc/add_new_qc.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:pluto_grid/pluto_grid.dart';

class QualityCheckScreen extends StatefulWidget {
  const QualityCheckScreen({super.key});

  @override
  State<QualityCheckScreen> createState() => _QualityCheckScreenState();
}

class _QualityCheckScreenState extends State<QualityCheckScreen> {
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  late final PlutoGridStateManager stateManager;
  final List<PlutoColumn> columns = [];
  final List<PlutoRow> rows = [];
  MasterEquipment? selectedMasterMachine;
  EquipmentModel? equipmentModel;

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

  List<PlutoColumn> getColumns() {
    List<PlutoColumn> columns = [];

    columns.add(
        getPlutoColumn("S No", "2", PlutoColumnType.text(), columnWidth: 100));

    columns.add(getPlutoColumn(
        "Date",
        "4",
        PlutoColumnType.date(
            format: "dd MMM yy, hh:mm a", headerFormat: "dd-MM-yy"),
        sort: PlutoColumnSort.descending));

    columns.add(getPlutoColumn("Machine Name", "5", PlutoColumnType.text(),
        columnWidth: 300));

    columns.add(getPlutoColumn("Description", "6", PlutoColumnType.text(),
        columnWidth: 300));

    columns.add(getPlutoColumn("Added By", "7", PlutoColumnType.text(),
        columnWidth: 200));

    columns.add(getPlutoColumn("QC Docs", "8", PlutoColumnType.text()));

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
        width: columnWidth);
  }

  Map<String, PlutoCell> getCellsForQC(QcList qcListModel, int index) {
    Map<String, PlutoCell> cells = <String, PlutoCell>{};

    cells.putIfAbsent("2", () => getCell("2", index.toString()));

    cells.putIfAbsent("4", () => getCell("4", qcListModel.getDateTime()));
    cells.putIfAbsent("5", () => getCell("5", qcListModel.machineName));
    cells.putIfAbsent("6", () => getCell("6", qcListModel.qcRemark));
    cells.putIfAbsent("7", () => getCell("7", qcListModel.addUserName));
    cells.putIfAbsent("8", () => getCell("8", qcListModel.qcImage));
    return cells;
  }

  PlutoCell getCell(
    String key,
    dynamic value,
  ) {
    return PlutoCell(value: value);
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
            child: FutureBuilder(
                future: APIManager().getEquipmentList(),
                builder: ((context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          LisColor.secondaryColor),
                    ));
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text('analyser not fount: ${snapshot.error}'));
                  } else {
                    final data = snapshot.data;
                    equipmentModel = data;
                    selectedMasterMachine = data!.equipmentList![0];
                    return buildScreen(data);
                    //return getMachineList(data);
                  }
                })),
          )),
    );
  }

  Widget buildScreen(EquipmentModel equipmentModel) {
    return Column(
      children: [
        filterAndRefresh(equipmentModel),
        const SizedBox(
          height: 10,
        ),
        Expanded(
          child: PlutoGrid(
            mode: PlutoGridMode.select,
            columns: getColumns(),
            rows: rows,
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
                fetch: fetch,
                stateManager: stateManager,
              );
            },
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Row(
          children: [
            const Text(
              "",
              style: TextStyle(color: Colors.white),
            ),
            const Spacer(),
            SizedBox(
              height: 36,
              child: ElevatedButton(
                style: LisStyles.submitButtonStyle,
                child: const Text(
                  'Add New QC',
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                onPressed: () {
                  showDialog(
                      context: context,
                      builder: (context) => const Dialog(
                            child: AddQualityControlScreen(),
                          ));
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<PlutoLazyPaginationResponse> fetch(
    PlutoLazyPaginationRequest request,
  ) async {
    // String machineId = selectedMasterMachine != null
    //     ? selectedMasterMachine!.equipmentId.toString()
    //     : "4c07e269-e680-4f80-8971-7292d2201f3c";
    String machineId = selectedMasterMachine!.equipmentId.toString();
    final response = await APIManager().getQualithyControlListAPI(
        fromDateLong!.millisecondsSinceEpoch,
        toDateLong!.millisecondsSinceEpoch,
        machineId);

    List<PlutoRow> fakeFetchedRows = [];

    // if (response.statusCode == 1 && response.qcList != null) {
    //   fakeFetchedRows = response.qcList!
    //       .map((e) => PlutoRow(cells: getCellsForQC(e)))
    //       .toList();
    // }

    if (response.statusCode == 1 && response.qcList != null) {
      fakeFetchedRows = response.qcList!.asMap().entries.map((entry) {
        int index = entry.key + 1;
        QcList qcListModel = entry.value;
        Map<String, PlutoCell> cells = getCellsForQC(qcListModel, index);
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

  Widget filterAndRefresh(EquipmentModel equipmentModel) {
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
              width: 30,
            ),
            //getMachineList(equipmentModel),
            FutureBuilder(
                future: APIManager().getEquipmentList(),
                builder: ((context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          LisColor.secondaryColor),
                    ));
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text('analyser not fount: ${snapshot.error}'));
                  } else {
                    final data = snapshot.data;
                    equipmentModel = data!;
                    selectedMasterMachine = data.equipmentList![0];
                    return getMachineList(data);
                  }
                })),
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
                  setState(() {});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget getMachineList(EquipmentModel equipmentModel) {
    return SizedBox(
      height: LisDimens.dropDownButtonHeight,
      width: 250,
      child: DropdownButtonFormField<MasterEquipment>(
        value: equipmentModel.equipmentList![0],
        decoration: LisStyles.dropDownButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items: equipmentModel.equipmentList
            ?.map<DropdownMenuItem<MasterEquipment>>((MasterEquipment value) {
          return DropdownMenuItem<MasterEquipment>(
            value: value,
            child: Text(
              value.equipmentName!,
              style: LisStyles.dropDownButtonMenuItemsTextStyle,
            ),
          );
        }).toList(),
        onChanged: (MasterEquipment? value) {
          setState(() {
            selectedMasterMachine = value;
          });
        },
      ),
    );
  }
}
