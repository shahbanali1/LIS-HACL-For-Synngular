import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_profile.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/master_profile_store.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class AddUpdateProfileScreen extends StatefulWidget {
  final MasterProfile? masterProfile;
  const AddUpdateProfileScreen({super.key, this.masterProfile});

  @override
  State<AddUpdateProfileScreen> createState() => _AddUpdateProfileState();
}

class _AddUpdateProfileState extends State<AddUpdateProfileScreen> {
  double fieldsMargin = 10;
  final TextEditingController _profileCodeController = TextEditingController();
  final TextEditingController _profileNameController = TextEditingController();
  late TextEditingController testController;
  bool isLoaderVisible = false;
  MasterTest? _selectedSystemTest;
  List<MasterTest> selectedTestList = [];
  PaginatorController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = PaginatorController();
    if (widget.masterProfile != null) {
      _profileCodeController.text =
          widget.masterProfile!.crmProfileId.toString();
      _profileNameController.text =
          widget.masterProfile!.profileName.toString();
      if (widget.masterProfile!.masterTestList != null &&
          widget.masterProfile!.masterTestList!.isNotEmpty) {
        selectedTestList = widget.masterProfile!.masterTestList!;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Container(
          decoration: const BoxDecoration(
            color: LisColor.backgroundColorLight,
            //  borderRadius: BorderRadius.all(Radius.circular(32)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getHeaderText(),
                  style:
                      const TextStyle(color: LisColor.colorWhite, fontSize: 24),
                ),
                const SizedBox(
                  height: 16,
                ),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Profile Code",
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                        ),
                        SizedBox(
                          height: fieldsMargin,
                        ),
                        SizedBox(
                          width: 250,
                          child: TextField(
                            cursorColor: Colors.white,
                            style: const TextStyle(color: Colors.white),
                            controller: _profileCodeController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white10,
                              isDense: true,
                              contentPadding: EdgeInsets.all(15),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly
                            ],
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
                        const Text(
                          "Profile Name",
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                        ),
                        SizedBox(
                          height: fieldsMargin,
                        ),
                        SizedBox(
                          width: 250,
                          child: TextField(
                            cursorColor: Colors.white,
                            style: const TextStyle(color: Colors.white),
                            controller: _profileNameController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white10,
                              isDense: true,
                              contentPadding: EdgeInsets.all(15),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    getAutoCompleteMasterTestsWidget("System Test"),
                  ],
                ),
                const SizedBox(
                  height: 16,
                ),
                getDataTable(),
                buttonContainerView(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget getDataTable() {
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: MasterTestStore().getBox().listenable(),
        builder: (context, box, child) {
          var datasource = ProfileTestDataSource(
            context,
            selectedTestList,
            onDeleteClick: onDeleteClick,
          );

          return PaginatedDataTable2(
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
            rowsPerPage: 99,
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
        numeric: false,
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
        'Remove',
        style: TextStyle(color: Colors.white, fontSize: 14),
      )),
    ];
  }

  Widget getAutoCompleteMasterTestsWidget(String label,
      {TextEditingController? testController}) {
    return SizedBox(
      width: 400,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(
            height: 5,
          ),
          Autocomplete<MasterTest>(
            initialValue: TextEditingValue(text: getInitialTextSuggestion()),
            displayStringForOption: _displayStringForOption,
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
              testController = textEditingController;
              return TextField(
                focusNode: focusNode,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                controller: testController,
                decoration: const InputDecoration(
                  hintText: "Search test",
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white10,
                  isDense: true,
                  contentPadding: EdgeInsets.all(15),
                ),
              );
            },
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text == '') {
                return const Iterable<MasterTest>.empty();
              }
              return _testOptions.where((MasterTest option) {
                return option
                    .toString()
                    .toLowerCase()
                    .contains(textEditingValue.text.toLowerCase());
              });
            },
            onSelected: (MasterTest selection) {
              _selectedSystemTest = selection;
              selectedTestList.add(selection);
              testController!.text = "";
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  static String _displayStringForOption(MasterTest option) =>
      "${option.testName!} (${option.crmTestId!})";
  static final List<MasterTest> _testOptions = MasterTestStore().getAll();

  String getInitialTextSuggestion() {
    if (_selectedSystemTest != null) {
      return _selectedSystemTest!.testName!;
    }
    return "";
  }

  String getHeaderText() {
    if (widget.masterProfile != null) {
      return "Edit Profile";
    }
    return "Add Profile";
  }

  Widget buttonContainerView() {
    return Column(
      children: [
        Visibility(
          visible: !isLoaderVisible,
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 40,
                  width: 150,
                  child: ElevatedButton(
                    style: LisStyles.cancelButtonStyle,
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(
                  width: 30,
                ),
                SizedBox(
                  height: 40,
                  width: 150,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: Text(
                      getButtonText(),
                      style: const TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      saveProfile();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        Visibility(
          visible: isLoaderVisible,
          child: const Row(
            children: [
              Text(
                "Saving, please wait...",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  onDeleteClick(MasterTest masterTest) {
    Commonfunctions.instance.confirmationDialogYesNo(
        context, "Are you sure to delete the test", () {
      selectedTestList.removeWhere(
          (element) => element.masterTestId == masterTest.masterTestId);
      setState(() {});
    }, null);
  }

  String getButtonText() {
    if (widget.masterProfile != null) {
      return "UPDATE";
    }
    return "SAVE";
  }

  saveProfile() {
    if (_profileCodeController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter profile code");
    } else if (_profileNameController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter profile name");
    } else if (selectedTestList.isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please search and select from system test");
    }
    // else if (selectedTestList.isNotEmpty && selectedTestList.length < 2) {
    //   Commonfunctions.instance.showDialogOk(
    //       context, "Please add at least tow system test for profile.");
    // }
    else {
      Commonfunctions.instance.confirmationDialogYesNo(
          context, getProfileSaveOrUpdateMessage(), () {
        saveProfileApi();
      }, null);
    }
  }

  String getProfileSaveOrUpdateMessage() {
    if (widget.masterProfile != null) {
      return "Are you sure? you want to update profile with given details.";
    }
    return "Are you sure? you want to add profile with given details.";
  }

  String getProfileSaveOrUpdateErrorTextMessage() {
    if (widget.masterProfile != null) {
      return "Unable to update profile. Please try again. Contact system administrator if the issue persist";
    }
    return "Unable to add profile. Please try again. Contact system administrator if the issue persist";
  }

  saveProfileApi() {
    setState(() {
      isLoaderVisible = true;
    });

    MasterProfile masterProfile = MasterProfile();
    masterProfile.crmProfileId = int.parse(_profileCodeController.text.trim());
    masterProfile.profileName = _profileNameController.text.trim();
    masterProfile.masterProfileId = getMasterProfileId();
    for (int i = 0; i < selectedTestList.length; i++) {
      masterProfile.crmTestIdList.add(selectedTestList[i].crmTestId.toString());
      debugPrint("CRM TEST ID: ${masterProfile.crmTestIdList}");
    }

    APIManager().addMasterProfile(masterProfile).then((value) {
      setState(() {
        isLoaderVisible = false;
      });

      if (value.statusCode == 1) {
        masterProfile.masterProfileId = value.masterProfileId;
        MasterProfileStore().addProfile(masterProfile);
        Navigator.pop(context);
      } else if (value.statusCode == -2) {
        Commonfunctions.instance
            .showDialogOk(context, value.message.toString());
      } else {
        Commonfunctions.instance
            .showDialogOk(context, getProfileSaveOrUpdateErrorTextMessage());
      }
    }).catchError((_) {
      setState(() {
        isLoaderVisible = false;
      });
      Commonfunctions.instance
          .showDialogOk(context, getProfileSaveOrUpdateErrorTextMessage());
    }).onError((error, stackTrace) {
      setState(() {
        isLoaderVisible = false;
      });
      Commonfunctions.instance.showDialogOk(
          context, "${getProfileSaveOrUpdateErrorTextMessage()}\n\n$error");
    });
  }

  String getMasterProfileId() {
    if (widget.masterProfile != null) {
      return widget.masterProfile!.masterProfileId.toString();
    }
    return "";
  }
}

class ProfileTestDataSource extends DataTableSource {
  final BuildContext context;
  final List<MasterTest> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;
  final void Function(MasterTest)? onDeleteClick;

  ProfileTestDataSource(
    this.context,
    this.dataHolder, {
    this.onDeleteClick,
  });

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
          dh.testName.toString(),
          style: const TextStyle(color: Colors.white70),
        )),
        DataCell(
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
