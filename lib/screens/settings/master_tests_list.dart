import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/machines/add_manual_test_range.dart';
import 'package:lis_desktop_app/screens/settings/master_test_form.dart';
import 'package:lis_desktop_app/widgets/page_controller.dart';

class MasterTestListScreen extends StatefulWidget {
  const MasterTestListScreen({super.key});

  @override
  State<MasterTestListScreen> createState() => _MasterTestListScreenState();
}

class _MasterTestListScreenState extends State<MasterTestListScreen> {
  PaginatorController? _controller;
  final _searchTextController = TextEditingController();
  var _searchTerm = "";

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
        decoration: const BoxDecoration(
          color: LisColor.backgroundColorLight,
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    "Master Test List",
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(
                    width: 30,
                  ),
                  SizedBox(
                    width: 225,
                    height: 35,
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchTerm = value;
                        });
                      },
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
                                _searchTerm = "";
                              });
                            },
                            icon: const Icon(
                              Icons.clear,
                              color: Colors.white60,
                            )),
                        hintText: "Search",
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
                      ),
                    ),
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
              const SizedBox(
                height: 10,
              ),
              FutureBuilder(
                  future: APIManager().getMasterTestList(),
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
                          child: Text('Test not found: ${snapshot.error}'));
                    } else {
                      final data = snapshot.data;
                      return getDataTable(data!);
                    }
                  })),
              Row(
                children: [
                  TablePageController(
                    _controller!,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 200,
                    height: 40,
                    child: ElevatedButton(
                      style: LisStyles.submitButtonStyle,
                      child: const Text(
                        'ADD NEW TEST',
                        style: TextStyle(color: LisColor.colorWhite),
                      ),
                      onPressed: () {
                        showDialog(
                            context: context,
                            builder: (context) => const Dialog(
                                  child: MasterTestForm(),
                                ));
                      },
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget getDataTable(MasterTestModel masterTestModel) {
    var masterTestList = masterTestModel.masterTestList;
    //var masterTestList = box.values.toList();
    if (_searchTerm.isNotEmpty) {
      List<MasterTest> filtered = [];
      for (var element in masterTestList!) {
        if (element.testName!
                .toLowerCase()
                .contains(_searchTerm.toLowerCase()) ||
            element.crmTestId!
                .toLowerCase()
                .contains(_searchTerm.toLowerCase()) ||
            element.shortName!
                .toLowerCase()
                .contains(_searchTerm.toLowerCase())) {
          filtered.add(element);
        }
      }
      masterTestList = filtered;
    }

    var datasource = PatientDataSource(context, masterTestList!);

    return Expanded(
      child: PaginatedDataTable2(
        headingRowColor: MaterialStateColor.resolveWith(
            (states) => const Color.fromARGB(255, 90, 111, 144)),
        horizontalMargin: 20,
        checkboxHorizontalMargin: 12,
        columnSpacing: 0,
        headingRowHeight: 40,
        wrapInCard: false,
        columns: _columns,
        source: datasource,
        controller: _controller,
        rowsPerPage: 15,
        hidePaginator: true,
        renderEmptyRowsInTheEnd: false,
      ),
    );
  }

  List<DataColumn> get _columns {
    return [
      const DataColumn(
        numeric: false,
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
          'Short Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'CRM Test ID',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Test For',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Test Type',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Result Type',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
          label: Text(
        'Action',
        style: TextStyle(color: Colors.white, fontSize: 14),
      )),
    ];
  }
}

class PatientDataSource extends DataTableSource {
  final BuildContext context;
  final List<MasterTest> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;

  PatientDataSource(this.context, this.dataHolder);

  void sort<T>(Comparable<T> Function(MasterTest d) getField, bool ascending) {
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
          dh.testName!,
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(
          Text(
            dh.shortName == null ? "" : dh.shortName!,
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ),
        DataCell(Text(
          dh.crmTestId!,
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.testFor ??= "",
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.manualTest! == true ? "Manual" : "Auto",
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(
          Text(
            dh.resultType!,
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                onPressed: () {
                  showDialog(
                      context: context,
                      builder: (context) => Dialog(
                            child: MasterTestForm(
                              masterTest: dh,
                            ),
                          ));
                },
                icon: Icon(
                  Icons.edit_note,
                  color: Colors.yellowAccent.shade700,
                ),
              ),
              const SizedBox(
                width: 20,
              ),
              Visibility(
                visible: dh.resultType.toString() != "Word" &&
                    dh.resultType.toString() != "Comment",
                child: IconButton(
                  onPressed: () {
                    showDialog(
                        context: context,
                        builder: (context) => Dialog(
                              child: AddManualTestRange(
                                masterTest: dh,
                              ),
                            ));
                  },
                  icon: Icon(Icons.insights,
                      color: LisColor.getBooleanColor(
                          dh.testValueRange != null &&
                              dh.testValueRange!.isNotEmpty)),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  @override
  int get rowCount => dataHolder.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}
