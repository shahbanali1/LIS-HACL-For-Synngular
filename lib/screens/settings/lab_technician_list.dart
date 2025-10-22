import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/lab_technician_models/lab_technician_users_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/settings/add_lab_technician.dart';
import 'package:lis_desktop_app/screens/settings/update_lab_technician.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/widgets/page_controller.dart';

class LabTechnicianListScreen extends StatefulWidget {
  const LabTechnicianListScreen({super.key});

  @override
  State<LabTechnicianListScreen> createState() =>
      _LabTechnicianListScreenState();
}

class _LabTechnicianListScreenState extends State<LabTechnicianListScreen> {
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
                    "Lab Technician List",
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(
                    width: 30,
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
                  future: APIManager().getLabTechnicianListAPI(),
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
                          child: Text('User not found: ${snapshot.error}'));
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
                        'ADD NEW LT',
                        style: TextStyle(color: LisColor.colorWhite),
                      ),
                      onPressed: () async {
                        final result = await showDialog<bool>(
                            context: context,
                            builder: (context) => const Dialog(
                                  child: AddLabTechnicianScreen(),
                                ));

                        if (result != null && result) {
                          setState(() {});
                        }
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

  Widget getDataTable(LabTechnicianUsersModel labTechnicianUsersModel) {
    var labTechnicianList = labTechnicianUsersModel.userList;

    var datasource =
        PatientDataSource(context, labTechnicianList!, () => setState(() {}));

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
          'Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Mobile',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Username',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Password',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Department',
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

  void _refreshScreeen() {
    setState(() {});
  }
}

class PatientDataSource extends DataTableSource {
  final BuildContext context;
  final List<UserList> dataHolder;
  final VoidCallback updateDeleteLT; // Add this line
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;

  PatientDataSource(this.context, this.dataHolder, this.updateDeleteLT);

  void sort<T>(Comparable<T> Function(UserList d) getField, bool ascending) {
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
        DataCell(Container(
          width: 50,
          child: Text(
            (index + 1).toString(),
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(Container(
          width: 150,
          child: Text(
            dh.fullName!,
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(
          Container(
            width: 200,
            child: Text(
              dh.mobileNumber == null ? "" : dh.mobileNumber!,
              style: const TextStyle(
                color: Colors.white70,
              ),
            ),
          ),
        ),
        DataCell(Container(
          width: 100,
          child: Text(
            dh.username ?? "",
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(Container(
          width: 80,
          child: Text(
            dh.password ?? "",
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(Container(
          width: 120,
          child: Text(
            dh.departmentName ??= "",
            style: const TextStyle(color: Colors.white70),
          ),
        )),
        DataCell(
          Row(
            children: [
              IconButton(
                onPressed: () async {
                  final result = await showDialog<bool>(
                      context: context,
                      builder: (context) => Dialog(
                            child: UpdateLabTechnicianScreen(
                              userId: dh.userId,
                            ),
                          ));
                  if (result != null && result) {
                    updateDeleteLT();
                  }
                },
                icon: Icon(
                  Icons.edit_note,
                  color: Colors.yellowAccent.shade700,
                ),
              ),
              const SizedBox(
                width: 20,
              ),
              IconButton(
                onPressed: () {
                  Commonfunctions.instance.confirmationDialogYesNo(context,
                      "Are you sure, you want to deactivate selected Lab Technician",
                      () {
                    Commonfunctions.instance
                        .showLoaderDialog(context, LisString.pleaseWait);
                    APIManager()
                        .removeLabTechnitianAPICall(dh.username.toString())
                        .then((value) {
                      Navigator.of(context).pop();
                      if (value.statusCode == 1) {
                        Commonfunctions.instance.showDialogOk(context,
                            "Lab Technician ${value.fullName} Deactivated Successfully");
                        updateDeleteLT();
                      } else {
                        Commonfunctions.instance.showDialogOk(context,
                            "Unable to deactivate selected lab technician please try again after some time");
                      }
                    }).onError((error, stackTrace) {
                      Navigator.of(context).pop();
                      Commonfunctions.instance.showDialogOk(context,
                          "Unable to deactivate Lab Technician. Please try again. Contact system administrator if the issue persist.\n\n$error");
                    }).catchError((error) {
                      Navigator.of(context).pop();
                      Commonfunctions.instance.showDialogOk(context,
                          "Unable to deactivate Lab Technician. Please try again. Contact system administrator if the issue persist");
                    });
                  }, null);

                  //
                },
                icon: const Icon(
                  Icons.remove_circle,
                  color: Colors.red,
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
