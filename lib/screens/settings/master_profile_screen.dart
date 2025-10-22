import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_profile.dart';
import 'package:lis_desktop_app/models/master_profile_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/settings/add_update_profile_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/widgets/page_controller.dart';

class MasterProfileScreen extends StatefulWidget {
  const MasterProfileScreen({super.key});

  @override
  State<MasterProfileScreen> createState() => _MasterProfileScreenState();
}

class _MasterProfileScreenState extends State<MasterProfileScreen> {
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
                    "Master Profile List",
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
              FutureBuilder(
                  future: APIManager().getMasterProfileData(),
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
                          child: Text('Profile not found: ${snapshot.error}'));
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
                  Visibility(
                    visible: SharedPreferenceData().getRoleCode() ==
                        LisConstants.admin,
                    child: SizedBox(
                      width: 200,
                      height: 40,
                      child: ElevatedButton(
                        style: LisStyles.submitButtonStyle,
                        child: const Text(
                          'ADD NEW PROFILE',
                          style: TextStyle(color: LisColor.colorWhite),
                        ),
                        onPressed: () {
                          showDialog(
                              context: context,
                              builder: (context) => const Dialog(
                                    child: AddUpdateProfileScreen(),
                                  )).then((value) {
                            setState(() {});
                          });
                        },
                      ),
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

  removeProfile(MasterProfile masterProfile) {
    APIManager().removeMasterProfile(masterProfile).then((value) {
      if (value.statusCode == LisDimens.successCode) {
        setState(() {});
      } else {
        Commonfunctions.instance.showDialogOk(
            context, "Unable to delete this profile please try again later");
      }
    }).catchError((error) {
      Commonfunctions.instance.showDialogOk(context,
          "Unable to delete profile. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
        context,
        "Unable to delete profile. Please try again. Contact system administrator if the issue persist\n\n$error"));
  }

  onEditClick(MasterProfile masterProfile) {
    showDialog(
        context: context,
        builder: (context) => Dialog(
              child: AddUpdateProfileScreen(
                masterProfile: masterProfile,
              ),
            )).then((value) {
      setState(() {});
    });
  }

  onDeleteClick(MasterProfile masterProfile) {
    Commonfunctions.instance.confirmationDialogYesNo(
        context, "Are you sure to delete the profile?", () {
      removeProfile(masterProfile);
    }, null);
  }

  Widget getDataTable(MasterProfileModel masterProfileModel) {
    var datasource = ProfileDataSource(
      context,
      masterProfileModel.masterProfileList!,
      onEditClick: onEditClick,
      onDeleteClick: onDeleteClick,
    );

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
          'S. No',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        numeric: false,
        label: Text(
          'Profile Code',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Profile Name',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
        const DataColumn(
            label: Text(
          'Action',
          style: TextStyle(color: Colors.white, fontSize: 14),
        )),
    ];
  }
}

class ProfileDataSource extends DataTableSource {
  final BuildContext context;
  final List<MasterProfile> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;
  final void Function(MasterProfile)? onEditClick;
  final void Function(MasterProfile)? onDeleteClick;
  final void Function(MasterProfile)? onTextDetailClick;

  ProfileDataSource(
    this.context,
    this.dataHolder, {
    this.onEditClick,
    this.onDeleteClick,
    this.onTextDetailClick,
  });

  void sort<T>(
      Comparable<T> Function(MasterProfile d) getField, bool ascending) {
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
          dh.crmProfileId.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(Text(
          dh.profileName.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
          DataCell(
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (onEditClick != null) {
                      onEditClick!(dh);
                    }
                  },
                  icon: Icon(
                    Icons.edit_note,
                    color: Colors.yellowAccent.shade700,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (onDeleteClick != null) {
                      onDeleteClick!(dh);
                    }
                  },
                  icon: const Icon(
                    Icons.remove_circle,
                    color: LisColor.errorColor,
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
