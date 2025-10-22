import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';
import 'package:lis_desktop_app/models/system_test.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/machines/add_test_to_machine.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/system_test_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/widgets/page_controller.dart';

class MachineTestDetailsScreen extends StatefulWidget {
  final Analyser labMachine;

  const MachineTestDetailsScreen({super.key, required this.labMachine});

  @override
  State<MachineTestDetailsScreen> createState() =>
      _MachineTestDetailsScreenState();
}

class _MachineTestDetailsScreenState extends State<MachineTestDetailsScreen> {
  PaginatorController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = PaginatorController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Container(
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white30),
            color: const Color.fromARGB(128, 33, 47, 60),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: buildScreen(),
          )),
    );
  }

  Widget buildScreen() {
    return Column(
      children: [
        header(),
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height - 210,
          child: Column(
            children: [
              SizedBox(
                height: 50,
                child: Row(
                  children: [
                    const Text(
                      "Tests Enabled",
                      style: TextStyle(color: Colors.white),
                    ),
                    const Spacer(),
                    Visibility(
                      visible: SharedPreferenceData().getRoleCode() ==
                          LisConstants.admin,
                      child: IconButton(
                          onPressed: () {
                            showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                      child: AddTestToMachine(
                                        labMachine: widget.labMachine,
                                      ),
                                    )).then((value) {
                              setState(() {});
                            });
                          },
                          icon: const Icon(Icons.add_circle,
                              color: LisColor.successColor)),
                    ),
                  ],
                ),
              ),
              const Divider(
                color: Colors.white24,
              ),
              getAllocatedTestsTable(),
            ],
          ),
        ),
        bottomPannel()
      ],
    );
  }

  Widget bottomPannel() {
    return Row(
      children: [
        TablePageController(
          _controller!,
        ),
        const Spacer(),
        ElevatedButton(
          style: LisStyles.cancelButtonStyle,
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text("Close"),
        ),
      ],
    );
  }

  Widget header() {
    return Container(
      height: 55,
      decoration: const BoxDecoration(
        color: Color.fromARGB(128, 33, 47, 60),
        borderRadius: BorderRadius.all(
          Radius.circular(32),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 18.0, right: 18.0),
        child: Row(
          children: [
            Text(
              "${widget.labMachine.machineName}",
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
            const SizedBox(
              width: 20,
            ),
            Text(
              "${widget.labMachine.equipmentName}/${widget.labMachine.equipmentCode}: ${widget.labMachine.connectionMedium}",
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
            const SizedBox(
              width: 20,
            ),
          ],
        ),
      ),
    );
  }

  // Widget getTable() {
  //   return Expanded(
  //     child: ValueListenableBuilder(
  //       valueListenable: MachineTestsStore(widget.labMachine.machineId!)
  //           .getBox()
  //           .listenable(),
  //       builder: (context, box, child) {
  //         List<PatientTest> dataRows = box.values.toList();
  //         var datasource = TestAllocatedDataSource(context, dataRows);

  //         return PaginatedDataTable2(
  //           headingRowColor: MaterialStateColor.resolveWith(
  //               (states) => const Color.fromARGB(255, 90, 111, 144)),
  //           horizontalMargin: 20,
  //           checkboxHorizontalMargin: 12,
  //           columnSpacing: 0,
  //           headingRowHeight: 40,
  //           wrapInCard: false,
  //           columns: _columns,
  //           source: datasource,
  //           rowsPerPage: 15,
  //           hidePaginator: true,
  //           renderEmptyRowsInTheEnd: false,
  //           controller: _controller,
  //         );
  //       },
  //     ),
  //   );
  // }

  void onEditSystemTest(TestForAnalyser test) {
    showDialog(
        context: context,
        builder: (context) => Dialog(
              child: AddTestToMachine(
                labMachine: widget.labMachine,
                systemTest: test,
              ),
            )).then((value) {
      setState(() {});
    });
  }

  Widget getAllocatedTestsTable() {
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: TestForAnalyserStore().getBox().listenable(),
        builder: (context, box, child) {
          List<TestForAnalyser> dataRows = box.values
              .where(
                  (element) => element.machineId == widget.labMachine.machineId)
              .toList();
          var datasource =
              SystemTestDataSource(context, dataRows, onEdit: onEditSystemTest);

          return PaginatedDataTable2(
            headingRowColor: MaterialStateColor.resolveWith(
                (states) => const Color.fromARGB(255, 90, 111, 144)),
            horizontalMargin: 20,
            checkboxHorizontalMargin: 12,
            columnSpacing: 0,
            headingRowHeight: 40,
            wrapInCard: false,
            columns: _taestListColumns,
            source: datasource,
            rowsPerPage: 199,
            hidePaginator: true,
            renderEmptyRowsInTheEnd: false,
          );
        },
      ),
    );
  }

  List<DataColumn> get _columns {
    return [
      const DataColumn(
        label: Text(
          'S. No',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Test Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Barcode',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Status',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    ];
  }

  List<DataColumn> get _taestListColumns {
    return [
      const DataColumn(
        label: Text(
          'S. No.',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Test Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Machine Test Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Machine Test Code',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
        const DataColumn(
          label: Text(
            'Action',
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
    ];
  }
}

class SystemTestDataSource extends DataTableSource {
  final BuildContext context;
  final List<TestForAnalyser> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;

  final void Function(TestForAnalyser)? onEdit;

  SystemTestDataSource(this.context, this.dataHolder, {this.onEdit});

  void sort<T>(
      Comparable<T> Function(TestForAnalyser d) getField, bool ascending) {
    dataHolder.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue, bValue)
          : Comparable.compare(bValue, aValue);
    });
    notifyListeners();
  }

  @override
  DataRow getRow(int index, [Color? color]) {
    final dh = dataHolder[index];
    return DataRow2.byIndex(
      index: index,
      color: color != null
          ? MaterialStateProperty.all(color)
          : (hasZebraStripes && index.isEven
              ? MaterialStateProperty.all(LisColor.backgroundColorLight)
              : null),
      cells: [
        DataCell(Text(
          (index + 1).toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          stringNullCheck(dh.testName),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          stringNullCheck(dh.machineTestName),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          stringNullCheck(dh.machineTestId),
          style: const TextStyle(color: Colors.white70),
        )),
        if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
          DataCell(
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (onEdit != null) {
                      onEdit!(dh);
                    }
                  },
                  icon: Icon(
                    Icons.edit_note,
                    color: Colors.yellowAccent.shade700,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Commonfunctions.instance.confirmationDialogYesNo(
                        context, "Are you sure you want to remove this test?",
                        () {
                      APIManager()
                          .removeMachineTest(dh.lisLabTestId)
                          .then((value) {
                        TestForAnalyserStore()
                            .removeSystemTest(dh.lisLabTestId!);
                        notifyListeners();
                      });
                    }, null);
                  },
                  icon: const Icon(
                    Icons.remove_circle,
                    color: LisColor.errorColor,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String stringNullCheck(String? status) {
    if (status == null) {
      return "";
    }

    return status;
  }

  String statusNullCheck(String? status) {
    if (status == null) {
      return "In Queue";
    }

    return status;
  }

  @override
  int get rowCount => dataHolder.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}
