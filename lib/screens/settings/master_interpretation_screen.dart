import 'dart:convert';

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_interpretation.dart';
import 'package:lis_desktop_app/models/master_interpretation_model.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/master_interpretation_store.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/widgets/page_controller.dart';
import 'package:flutter_quill/flutter_quill.dart' as quil;
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';

class MasterInterpretationScreen extends StatefulWidget {
  const MasterInterpretationScreen({super.key});

  @override
  State<MasterInterpretationScreen> createState() =>
      _MasterInterpretationListScreenState();
}

class _MasterInterpretationListScreenState
    extends State<MasterInterpretationScreen> {
  PaginatorController? _paginatorController;
  quil.QuillController _editorController = quil.QuillController.basic();
  MasterTest? _selectedSystemTest;
  bool isFromEditInterpretation = false;
  bool _isPrintProfileChecked = false;
  bool _isPrintTestChecked = false;
  String selectedMasterInterpretationtId = "";

  @override
  void initState() {
    super.initState();
    _paginatorController = PaginatorController();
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
                    "Master Intetpretation List",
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
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height - 150,
                child: Row(
                  children: [
                    FutureBuilder(
                        future: APIManager().getAllMasterInterPretation(),
                        builder: ((context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Expanded(
                              flex: 4,
                              child: Center(
                                  child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    LisColor.secondaryColor),
                              )),
                            );
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text(
                                    'Profile not found: ${snapshot.error}'));
                          } else {
                            final data = snapshot.data;
                            return getDataTable(data!);
                          }
                        })),
                    const VerticalDivider(
                      color: Colors.white24,
                    ),
                    getInterpretationWidget(),
                  ],
                ),
              ),
              getTableBottomView()
            ],
          ),
        ),
      ),
    );
  }

  static String _displayStringForOption(MasterTest option) =>
      "${option.testName.toString()} (${option.crmTestId.toString()})";
  static final List<MasterTest> _testOptions = MasterTestStore().getAll();

  String getInitialTextSuggestion() {
    if (_selectedSystemTest != null) {
      return _selectedSystemTest!.testName!;
    }
    return "";
  }

  TextEditingController fillInitialSuggestionText(
      TextEditingController controller) {
    controller.text = getInitialTextSuggestion();
    return controller;
  }

  Widget getAutoCompleteMasterTestsWidget(String label,
      {TextEditingController? controller}) {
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
              return TextField(
                onChanged: (value) {
                  if (value.isEmpty) {
                    _selectedSystemTest = null;
                    setState(() {});
                  }
                },
                focusNode: focusNode,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                controller: fillInitialSuggestionText(textEditingController),
                decoration: InputDecoration(
                  hintText: "Search test",
                  hintStyle:
                      const TextStyle(color: Colors.white38, fontSize: 12),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white10,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(15),
                  suffixIcon: Visibility(
                    visible: textEditingController.text.isNotEmpty,
                    child: IconButton(
                      icon: const Icon(Icons.clear),
                      color: Colors.white,
                      onPressed: () {
                        textEditingController.clear();
                        _selectedSystemTest = null;
                        setState(() {});
                      },
                    ),
                  ),
                ),
              );
            },
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text == '') {
                return const Iterable<MasterTest>.empty();
              } else if (_selectedSystemTest != null) {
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
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  List<MasterInterpretation> filterBySelectedTest(
      List<MasterInterpretation> commentList) {
    if (_selectedSystemTest == null) {
      return commentList;
    }

    List<MasterInterpretation> filteredList = [];
    for (MasterInterpretation masterInterpretation in commentList) {
      MasterInterpretation mi = MasterInterpretationStore()
          .findByCrmId(masterInterpretation.crmTestId!);
      if (mi.crmTestId.toString() == _selectedSystemTest!.crmTestId) {
        filteredList.add(masterInterpretation);
      }
    }
    if (filteredList.isEmpty) {
      return commentList;
    } else {
      return filteredList;
    }
  }

  Widget getTableBottomView() {
    return Expanded(
      flex: 4,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          TablePageController(
            _paginatorController!,
          ),
          const Spacer(),
          const Divider(
            thickness: .5,
            color: Colors.white54,
          ),
          buttonContainer(),
        ],
      ),
    );
  }

  Widget getInterpretationWidget() {
    return Expanded(
        flex: 6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //getDropdownWidget(),
            getAutoCompleteMasterTestsWidget(
                "Select Test (to which the interpretation to be added)"),
            const SizedBox(
              height: 16,
            ),
            getPrintOption(),
            const SizedBox(
              height: 16,
            ),
            const Divider(
              thickness: .5,
              color: Colors.white54,
            ),
            quil.QuillToolbar.basic(
              controller: _editorController,
              axis: Axis.horizontal,
              showBackgroundColorButton: false,
              showSearchButton: false,
              showLink: false,
              showFontFamily: false,
              showFontSize: false,
              showUndo: false,
              showRedo: false,
              showColorButton: false,
              showCodeBlock: false,
              showQuote: false,
              showSmallButton: true,
            ),

            const SizedBox(
              height: 16,
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(color: Colors.white),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: quil.QuillEditor.basic(
                    controller: _editorController,
                    readOnly: false, // true for view only mode
                  ),
                ),
              ),
            ),
          ],
        ));
  }

  Widget getPrintOption() {
    return Container(
      width: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: LisColor.backgroundColorDark,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: CheckboxListTile(
              side: MaterialStateBorderSide.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return const BorderSide(color: LisColor.infoColor);
                } else {
                  return const BorderSide(color: Colors.white);
                }
              }),
              fillColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return LisColor.infoColor;
                }
                return null;
              }),
              title: const Text(
                'Print profile',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              value: _isPrintProfileChecked,
              onChanged: (bool? value) {
                setState(() {
                  _isPrintProfileChecked = value!;
                });
              },
            ),
          ),
          const SizedBox(
            width: 16,
          ),
          Expanded(
            child: CheckboxListTile(
              side: MaterialStateBorderSide.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return const BorderSide(color: LisColor.infoColor);
                } else {
                  return const BorderSide(color: Colors.white);
                }
              }),
              fillColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return LisColor.infoColor;
                }
                return null;
              }),
              title: const Text(
                'Print test',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              value: _isPrintTestChecked,
              onChanged: (bool? value) {
                setState(() {
                  _isPrintTestChecked = value!;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  validateAndUpdateInterpertation() {
    if (_selectedSystemTest == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select master test form dropdown");
    } else if (_editorController.document.isEmpty()) {
      Commonfunctions.instance
          .showDialogOk(context, "Please write interpretation before save");
    } else {
      if (selectedMasterInterpretationtId.isNotEmpty) {
        Commonfunctions.instance.confirmationDialogYesNo(
            context, "Are you sure to update selected interpretation", () {
          updateInterpretation(selectedMasterInterpretationtId);
        }, null);
      }
    }
  }

  updateInterpretation(String masterInterpretationId) {
    final deltaJson = _editorController.document.toDelta().toJson();
    final converter = QuillDeltaToHtmlConverter(
      List.castFrom(deltaJson),
      ConverterOptions.forEmail(),
    );

    final html = converter.convert();

    final interpretation = MasterInterpretation();
    interpretation.crmTestId =
        int.parse(_selectedSystemTest!.crmTestId.toString());
    interpretation.interpretationText =
        _editorController.document.toPlainText();
    interpretation.interpretationJson = jsonEncode(deltaJson);
    interpretation.interpretationHtml = html;
    interpretation.printProfile = _isPrintProfileChecked;
    interpretation.printTest = _isPrintTestChecked;
    interpretation.interpretationId = masterInterpretationId;
    APIManager().updateMasterInterpretation(interpretation).then((value) {
      if (value.statusCode == LisDimens.successCode) {
        //MasterInterpretationStore().addInterpretation(interpretation);
        _clearInputFields();
        isFromEditInterpretation = false;
        Commonfunctions.instance
            .showDialogOk(context, "Interpretation Updated");
      } else {
        Commonfunctions.instance.showDialogOk(context,
            "Unable to update this interpretation please try again later");
      }
    }).catchError((error) {
      Commonfunctions.instance.showDialogOk(context,
          "Unable to Update interpretation. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
        context,
        "Unable to Update interpretation. Please try again. Contact system administrator if the issue persist \n\n$error"));
  }

  Widget buttonContainer() {
    return isFromEditInterpretation
        ? Row(
            children: [
              SizedBox(
                width: 150,
                height: 30,
                child: ElevatedButton(
                  style: LisStyles.cancelButtonStyle,
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    isFromEditInterpretation = false;
                    _clearInputFields();
                  },
                ),
              ),
              const SizedBox(
                width: 50,
              ),
              Visibility(
                visible:
                    SharedPreferenceData().getRoleCode() == LisConstants.admin,
                child: SizedBox(
                  width: 150,
                  height: 30,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      'UPDATE',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      validateAndUpdateInterpertation();
                    },
                  ),
                ),
              ),
            ],
          )
        : Visibility(
            visible: SharedPreferenceData().getRoleCode() == LisConstants.admin,
            child: SizedBox(
              height: 35,
              child: ElevatedButton(
                style: LisStyles.submitButtonStyle,
                child: const Text(
                  'SAVE',
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                onPressed: () {
                  validateAndSaveInterpretation();
                },
              ),
            ),
          );
  }

  validateAndSaveInterpretation() {
    if (_selectedSystemTest == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select master test form dropdown");
    } else if (_editorController.document.isEmpty()) {
      Commonfunctions.instance
          .showDialogOk(context, "Please write interpretation before save");
    } else {
      Commonfunctions.instance.confirmationDialogYesNo(
          context, "Are your sure? you want to save interpretation", () {
        final deltaJson = _editorController.document.toDelta().toJson();
        final converter = QuillDeltaToHtmlConverter(
          List.castFrom(deltaJson),
          ConverterOptions.forEmail(),
        );

        final html = converter.convert();

        final interpretation = MasterInterpretation();
        interpretation.crmTestId =
            int.parse(_selectedSystemTest!.crmTestId.toString());
        interpretation.interpretationText =
            _editorController.document.toPlainText();
        interpretation.interpretationJson = jsonEncode(deltaJson);
        interpretation.interpretationHtml = html;
        interpretation.printProfile = _isPrintProfileChecked;
        interpretation.printTest = _isPrintTestChecked;
        APIManager().addMasterInterpretation(interpretation).then((value) {
          if (value.statusCode == 1) {
            interpretation.interpretationId = value.interpretationId;
            //MasterInterpretationStore().addInterpretation(interpretation);
            Commonfunctions.instance
                .showDialogOk(context, "Intetpretation saved");
            _clearInputFields();
          } else if (value.statusCode == -1) {
            Commonfunctions.instance.showDialogOk(context,
                "Interpretation already added for seleced test. Please select another test add interpretation or upadte existing one.");
          } else {
            Commonfunctions.instance.showDialogOk(context,
                "Unable to add interpretation. Please try again. Contact system administrator if the issue persist");
          }
        }).catchError((error) {
          Commonfunctions.instance.showDialogOk(context,
              "Unable to add interpretation. Please try again. Contact system administrator if the issue persist");
        }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
            context,
            "Unable to add interpretation. Please try again. Contact system administrator if the issue persist \n\n$error"));
      }, null);
    }
  }

  void _clearInputFields() {
    _editorController.clear();

    setState(() {
      _selectedSystemTest = null;
    });
  }

  removeInterpretation(String masterInterpretationId) {
    APIManager().removeMasterInterpretation(masterInterpretationId).then(
        (value) {
      if (value.statusCode == LisDimens.successCode) {
        // MasterInterpretationStore()
        //     .removeInterpretation(masterInterpretationId);
        setState(() {});
      } else {
        Commonfunctions.instance.showDialogOk(context,
            "Unable to remove this intetpretation please try again later");
      }
    }).catchError((error) {
      Commonfunctions.instance.showDialogOk(context,
          "Unable to remove interpretation. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
        context,
        "Unable to remove interpretation. Please try again. Contact system administrator if the issue persist\n\n$error"));
  }

  onEditClick(MasterInterpretation interpretations) {
    var masterTest =
        MasterTestStore().findByCrmTestId(interpretations.crmTestId.toString());
    selectedMasterInterpretationtId =
        interpretations.interpretationId.toString();
    _isPrintProfileChecked = interpretations.printProfile!;
    _isPrintTestChecked = interpretations.printTest!;

    if (masterTest.crmTestId != "-1") {
      _selectedSystemTest = masterTest;
    }

    _editorController = quil.QuillController(
      document: quil.Document.fromJson(
          jsonDecode(interpretations.interpretationJson!)),
      selection: const TextSelection.collapsed(offset: 0),
    );

    isFromEditInterpretation = true;
    setState(() {});
  }

  onDeleteClick(MasterInterpretation interpretations) {
    Commonfunctions.instance.confirmationDialogYesNo(
        context, "Are you sure to remove the interpretation?", () {
      removeInterpretation(interpretations.interpretationId.toString());
    }, null);
  }

  Widget getDataTable(MasterInterpretationModel masterInterpretationModel) {
    List<MasterInterpretation> masterinterpretationList = [];

    masterinterpretationList = masterInterpretationModel.interpretations!;
    masterinterpretationList = filterBySelectedTest(masterinterpretationList);
    var datasource = MasterInterPretationDataSource(
        context, masterinterpretationList,
        onDeleteClick: onDeleteClick, onEditClick: onEditClick);

    return Expanded(
      flex: 4,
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
        controller: _paginatorController,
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
          'Interpretation',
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
          'Print',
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

class MasterInterPretationDataSource extends DataTableSource {
  final BuildContext context;
  final List<MasterInterpretation> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;
  final void Function(MasterInterpretation)? onEditClick;
  final void Function(MasterInterpretation)? onDeleteClick;

  MasterInterPretationDataSource(this.context, this.dataHolder,
      {this.onEditClick, this.onDeleteClick});

  void sort<T>(
      Comparable<T> Function(MasterInterpretation d) getField, bool ascending) {
    dataHolder.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue, bValue)
          : Comparable.compare(bValue, aValue);
    });
    notifyListeners();
  }

  String getTestName(String crmTestId) {
    var masterTest = MasterTestStore().findByCrmTestId(crmTestId);

    if (masterTest.crmTestId != "-1") {
      return masterTest.testName!;
    }
    return "";
  }

  String getPrintText(bool isProfile, bool isTest) {
    String printText = "";
    if (isProfile && isTest) {
      printText = "Both";
    } else if (!isProfile && !isTest) {
      printText = "None";
    } else if (isProfile && !isTest) {
      printText = "Profile";
    } else if (!isProfile && isTest) {
      printText = "Test";
    }
    return printText;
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
          dh.interpretationText.toString(),
          style: const TextStyle(color: Colors.white70),
          maxLines: 2,
        )),
        DataCell(
          Text(
            getTestName(dh.crmTestId!.toString()),
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ),
        DataCell(Text(
          getPrintText(dh.printProfile!, dh.printTest!),
          style: const TextStyle(
            color: Colors.white70,
          ),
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
                    color: LisColor.colorRed,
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
