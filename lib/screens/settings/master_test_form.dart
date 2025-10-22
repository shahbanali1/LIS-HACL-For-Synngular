import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_test_department.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/models/sample_test_list.dart';
import 'package:lis_desktop_app/models/test_help_value.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/department_test_store.dart';
import 'package:lis_desktop_app/storage/sample_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class MasterTestForm extends StatefulWidget {
  final MasterTest? masterTest;
  const MasterTestForm({super.key, this.masterTest});

  @override
  State<MasterTestForm> createState() => _MasterTestFormState();
}

class _MasterTestFormState extends State<MasterTestForm> {
  final TextEditingController _testNameController = TextEditingController();
  final TextEditingController _testShortNameController =
      TextEditingController();
  final TextEditingController _crmTestIdController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _techniqueController = TextEditingController();
  final TextEditingController _dependentController = TextEditingController();

  final TextEditingController _helpValueTextController =
      TextEditingController();
  final TextEditingController _resultFormulaController =
      TextEditingController();
  final List<String> _testFor = ["Both", "Male", "Female"];
  bool _isManualTest = false;
  bool _isBlankAuthorize = false;
  bool _isDependent = false;
  final List<String> _resultType = ["Numeric", "Text", "Comment"];
  SampleTestList? _selectedSampleType;
  MasterTestDepartments? _selectedDepartment;
  bool isAbNormalHelpValue = false;
  bool displayAsReferenceValue = false;

  String _selectedTestFor = "";
  String _selectedResultType = "";
  bool _isUpdate = false;
  List<SampleTestList>? masterSampleTestList;
  List<MasterTestDepartments>? masterDepartmentList;
  List<TestHelpValue> masterTestHelpValue = [];

  @override
  void initState() {
    super.initState();

    masterSampleTestList = SampleTestStore().getAllSampleTest();
    masterDepartmentList = DepartmentTestStore().getAllTestDepartment();

    APIManager().getAllSampleTest().then((value) {
      if (value.statusCode == 1) {
        masterSampleTestList = value.testSampleList!;
      }
    });

    APIManager().getAllDepartments().then((value) {
      if (value.statusCode == 1) {
        masterDepartmentList = value.masterTestDepartments!;
      }
    });

    if (widget.masterTest != null) {
      _testNameController.text = widget.masterTest!.testName!;
      _testShortNameController.text = widget.masterTest!.shortName!;
      _crmTestIdController.text = widget.masterTest!.crmTestId!;
      _isManualTest = widget.masterTest!.manualTest!;
      _isBlankAuthorize = boolNullCheck(widget.masterTest!.blankAuthorize);
      _isDependent = boolNullCheck(widget.masterTest!.dependentTest);
      _selectedTestFor = widget.masterTest!.testFor!;
      _selectedResultType = widget.masterTest!.resultType!;
      _isUpdate = true;

      if (widget.masterTest!.unit != null) {
        _unitController.text = widget.masterTest!.unit!;
      }
      if (widget.masterTest!.technique != null) {
        _techniqueController.text = widget.masterTest!.technique!;
      }
      if (widget.masterTest!.testSampleId != null &&
          widget.masterTest!.testSampleId.toString().isNotEmpty) {
        _selectedSampleType = getSelectedSampleType();
      }
      if (widget.masterTest!.masterTestDepartmentId != null &&
          widget.masterTest!.masterTestDepartmentId.toString().isNotEmpty) {
        _selectedDepartment = getSelectedDepartment();
      }

      if (widget.masterTest!.resultFormula != null) {
        _resultFormulaController.text = widget.masterTest!.resultFormula!;
      }

      if (widget.masterTest!.testHelpValue != null) {
        masterTestHelpValue = widget.masterTest!.testHelpValue!;
      }
      if (widget.masterTest!.dependentOnTestId != null) {
        _dependentController.text = widget.masterTest!.dependentOnTestId!;
      }
    }
  }

  bool boolNullCheck(bool? isBoolChecked) {
    if (isBoolChecked != null && isBoolChecked) {
      return true;
    } else {
      return false;
    }
  }

  SampleTestList? getSelectedSampleType() {
    return masterSampleTestList!.firstWhere(
        (element) =>
            element.sampleTestId == widget.masterTest!.testSampleId.toString(),
        orElse: () => SampleTestList());
  }

  MasterTestDepartments? getSelectedDepartment() {
    return masterDepartmentList!.firstWhere(
        (element) =>
            element.masterTestDepartmentId ==
            widget.masterTest!.masterTestDepartmentId.toString(),
        orElse: () => MasterTestDepartments());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Container(
        decoration: const BoxDecoration(
          color: LisColor.backgroundColorLight,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text(
                      getTitle(),
                      style: const TextStyle(color: Colors.white),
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
              ),
              const Divider(
                height: .1,
                color: Colors.white30,
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getTextFieldWidget("Test Name",
                      controller: _testNameController),
                  const SizedBox(
                    width: 20,
                  ),
                  getTextFieldWidget("Short Name",
                      controller: _testShortNameController),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getTextFieldWidget("CRM Test ID",
                      controller: _crmTestIdController),
                  const SizedBox(
                    width: 20,
                  ),
                  getDropDownFieldWidget(
                    "Test For",
                    suggestions: _testFor,
                    selectedValue: _selectedTestFor,
                    hintText: "Male, Female, Both",
                    onSelected: (p0) {
                      _selectedTestFor = p0;
                    },
                  )
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getAutoCompleteMasterTestsWidget("Sample Type"),
                  const SizedBox(
                    width: 20,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Department",
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      SizedBox(
                        width: 255,
                        height: 40,
                        child: DropdownButtonFormField<MasterTestDepartments>(
                          value: _selectedDepartment,
                          decoration: LisStyles.dropDownButtonDecoration,
                          style: LisStyles.dropDownButtonTextStyle,
                          iconEnabledColor: Colors.white,
                          isExpanded: true,
                          dropdownColor: LisColor.backgroundColorDark,
                          items: masterDepartmentList!
                              .map<DropdownMenuItem<MasterTestDepartments>>(
                                  (MasterTestDepartments value) {
                            return DropdownMenuItem<MasterTestDepartments>(
                              value: value,
                              child: Text(
                                value.masterTestDepartmentName.toString(),
                                style:
                                    LisStyles.dropDownButtonMenuItemsTextStyle,
                              ),
                            );
                          }).toList(),
                          onChanged: (MasterTestDepartments? value) {
                            //setState(() {
                            _selectedDepartment = value;
                            //});
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getTextFieldWidget("Unit", controller: _unitController),
                  const SizedBox(
                    width: 20,
                  ),
                  getTextFieldWidget("Technique",
                      controller: _techniqueController),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              SizedBox(
                width: 530,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    getCheckboxFieldWidget(
                      "Is Dependent Test",
                      selectedValue: _isDependent,
                      uncheckedHint: "Test is not Dependent",
                      checkedHint: "Test is Dependent",
                      onChanged: (value) {
                        setState(() {
                          _isDependent = value!;
                        });
                      },
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    Visibility(
                      visible: _isDependent,
                      child: getTextFieldWidget("Dependent on test id",
                          controller: _dependentController),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getCheckboxFieldWidget(
                    "Is Blank Authorize",
                    selectedValue: _isBlankAuthorize,
                    uncheckedHint: "Blank is not Authorize",
                    checkedHint: "Blank is Authorize",
                    onChanged: (value) {
                      setState(() {
                        _isBlankAuthorize = value!;
                      });
                    },
                  ),
                  const SizedBox(
                    width: 20,
                  ),
                  getDropDownFieldWidget(
                    "Result Type",
                    suggestions: _resultType,
                    selectedValue: _selectedResultType,
                    hintText: "Text, Numeric, Comment",
                    onSelected: (p0) {
                      _selectedResultType = p0;
                      //setState(() {});
                    },
                  ),
                ],
              ),
              Visibility(
                visible: _selectedResultType.toLowerCase().contains("num"),
                child: Container(
                  width: 255 + 255 + 20,
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: LisColor.backgroundColorDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      getTextFieldWidget("Result Formula",
                          controller: _resultFormulaController,
                          width: 255 + 255),
                    ],
                  ),
                ),
              ),
              Visibility(
                visible: _selectedResultType == "Text",
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: LisColor.backgroundColorDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Help Values",
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(
                        width: 255 + 255 + 20,
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            getTextFieldWidget("Value Text",
                                controller: _helpValueTextController,
                                width: 150),
                            getCheckboxFieldWidget(
                              "",
                              selectedValue: isAbNormalHelpValue,
                              checkedHint: "Abnormal Value",
                              uncheckedHint: "Normal Value",
                              width: 140,
                              onChanged: (p0) {
                                isAbNormalHelpValue = p0!;
                                setState(() {});
                              },
                            ),
                            getCheckboxFieldWidget(
                              "",
                              selectedValue: displayAsReferenceValue,
                              checkedHint: "Reference Value",
                              uncheckedHint: "Reference Value",
                              width: 135,
                              onChanged: (p0) {
                                displayAsReferenceValue = p0!;
                                setState(() {});
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: IconButton(
                                onPressed: () {
                                  if (masterTestHelpValue.isEmpty) {
                                    masterTestHelpValue = [];
                                  }

                                  for (TestHelpValue testHelpValue
                                      in masterTestHelpValue) {
                                    if (testHelpValue.helpValue ==
                                        _helpValueTextController.text) {
                                      Commonfunctions.instance.showDialogOk(
                                          context, "Value already added");
                                      return;
                                    }

                                    if (displayAsReferenceValue &&
                                        testHelpValue.isReferenceValue!) {
                                      Commonfunctions.instance.showDialogOk(
                                          context,
                                          "Reference value already set");
                                      return;
                                    }
                                  }

                                  TestHelpValue testHelpValue = TestHelpValue(
                                      helpValue: _helpValueTextController.text,
                                      isAbnormal: isAbNormalHelpValue,
                                      isReferenceValue:
                                          displayAsReferenceValue);

                                  masterTestHelpValue.add(testHelpValue);

                                  _helpValueTextController.text = "";
                                  displayAsReferenceValue = false;
                                  isAbNormalHelpValue = false;

                                  setState(() {});
                                },
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: LisColor.successColor,
                                  size: 30,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 255 + 255 + 20,
                        child: Wrap(
                          children: getHelpValuesWidgets(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 35,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 40,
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
                    width: 50,
                  ),
                  Visibility(
                    visible: SharedPreferenceData().getRoleCode() ==
                        LisConstants.admin,
                    child: SizedBox(
                      width: 200,
                      height: 40,
                      child: ElevatedButton(
                        style: LisStyles.submitButtonStyle,
                        child: const Text(
                          'SAVE',
                          style: TextStyle(color: LisColor.colorWhite),
                        ),
                        onPressed: () {
                          save();
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getInitialTextSuggestion() {
    if (_selectedSampleType != null) {
      return _selectedSampleType!.sampleName.toString();
    }
    return "";
  }

  static String _displayStringForOption(SampleTestList option) =>
      option.sampleName!;
  // static final List<SampleTestList> _testOptions =
  //     SampleTestStore().getAllSampleTest();

  //  static String _displayStringForOption(SampleTestList option) =>
  //     option.sampleName!;
  // static final List<SampleTestList> _testOptions =
  //     SampleTestStore().getAllSampleTest();

  Widget getAutoCompleteMasterTestsWidget(String label,
      {TextEditingController? controller}) {
    return SizedBox(
      width: 255,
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
          Autocomplete<SampleTestList>(
            initialValue: TextEditingValue(text: getInitialTextSuggestion()),
            displayStringForOption: _displayStringForOption,
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
              return TextField(
                focusNode: focusNode,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                controller: textEditingController,
                decoration: const InputDecoration(
                  hintText: "Search sample type",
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
                return const Iterable<SampleTestList>.empty();
              }
              return masterSampleTestList!.where((SampleTestList option) {
                return option
                    .toString()
                    .toLowerCase()
                    .contains(textEditingValue.text.toLowerCase());
              });
            },
            onSelected: (SampleTestList selection) {
              _selectedSampleType = selection;
            },
          ),
        ],
      ),
    );
  }

  List<Widget> getHelpValuesWidgets() {
    var widgets = <Widget>[];
    if (masterTestHelpValue.isNotEmpty) {
      for (TestHelpValue testHelpValue in masterTestHelpValue) {
        testHelpValue.isReferenceValue ??= false;
        widgets.add(
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: LisColor.backgroundColorLight,
              borderRadius: BorderRadius.circular(10),
            ),
            width: 240,
            padding: const EdgeInsets.all(6.0),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      testHelpValue.helpValue!,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    Text(
                      testHelpValue.isAbnormal! == true ? "Abnormal" : "Normal",
                      style: TextStyle(
                          color: testHelpValue.isAbnormal! == true
                              ? LisColor.errorColor
                              : Colors.white70,
                          fontSize: 12),
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    Text(
                      testHelpValue.isReferenceValue! == true
                          ? "Reference Value"
                          : "",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    if (widget.masterTest != null &&
                        widget.masterTest!.testHelpValue!.length == 1) {
                      widget.masterTest!.testHelpValue!.remove(testHelpValue);
                      setState(() {});
                    } else {
                      masterTestHelpValue.remove(testHelpValue);
                      setState(() {});
                    }
                  },
                  icon: const Icon(
                    Icons.remove_circle,
                    color: LisColor.colorRed,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    return widgets;
  }

  void save() {
    //validation

    if (_testNameController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter test name");
      return;
    } else if (_testShortNameController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter short name");
      return;
    } else if (_crmTestIdController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter crm test id");
      return;
    } else if (_selectedTestFor.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please Select test for");
      return;
    } else if (_selectedResultType.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please Select result type");
      return;
    } else if (_selectedSampleType == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please search and select sample Type");
      return;
    } else if (_selectedDepartment == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select department from dropdown");
      return;
    } else if (_isDependent == true &&
        _dependentController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter dependent test id");
      return;
    } else if (_helpValueTextController.text.trim().isNotEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please add enterd help value");
      return;
    }

    var masterTest = widget.masterTest;

    masterTest ??= MasterTest();

    masterTest.testName = _testNameController.text;
    masterTest.shortName = _testShortNameController.text;
    masterTest.crmTestId = _crmTestIdController.text;
    masterTest.testFor = _selectedTestFor;
    masterTest.manualTest = _isManualTest;
    masterTest.blankAuthorize = _isBlankAuthorize;
    masterTest.dependentTest = _isDependent;
    masterTest.resultType = _selectedResultType;
    masterTest.testSampleId = _selectedSampleType!.sampleTestId.toString();
    masterTest.masterTestDepartmentId =
        _selectedDepartment!.masterTestDepartmentId.toString();
    masterTest.unit = _unitController.text.trim().toString();
    masterTest.dependentOnTestId = _dependentController.text.trim().toString();
    masterTest.technique = _techniqueController.text.trim().toString();
    masterTest.resultFormula = _resultFormulaController.text.trim().toString();
    masterTest.testHelpValue = masterTestHelpValue;

    if (_isUpdate) {
//update logic POST /updateMasterTest
      APIManager().updateMasterTest(masterTest).then((value) {
        if (value.statusCode == LisDimens.successCode) {
          //resyncTestList();
          Commonfunctions.instance.showDialogOk(
              context, "Master Test Updated successfully", onOkClick: () {
            Navigator.of(context).pop();
          });
        } else {
          Commonfunctions.instance.showDialogOk(
              context, "Unable to update Master Test please try again later",
              onOkClick: () {
            Navigator.of(context).pop();
          });
        }
      }).catchError((error) {
        Commonfunctions.instance.showDialogOk(context,
            "Unable to update Master Test. Please try again. Contact system administrator if the issue persist");
      }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
          context,
          "Unable to update Master Test. Please try again. Contact system administrator if the issue persist.\n\n$error"));
    } else {
      masterTest.groupId = SharedPreferenceData().getUserGroupId();
//add new logic POST /addMasterTest
      APIManager().addMasterTest(masterTest).then((value) {
        if (value.statusCode == LisDimens.successCode) {
          //resyncTestList();
          Commonfunctions.instance.showDialogOk(
              context, "Master Test Added successfully", onOkClick: () {
            Navigator.of(context).pop();
          });
        } else {
          Commonfunctions.instance.showDialogOk(
              context, "Unable to add Master Test please try again later",
              onOkClick: () {
            Navigator.of(context).pop();
          });
        }
      }).catchError((error) {
        Commonfunctions.instance.showDialogOk(context,
            "Unable to add Master Test. Please try again. Contact system administrator if the issue persist");
      }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
          context,
          "Unable to add Master Test. Please try again. Contact system administrator if the issue persist.\n\n$error"));
    }
  }

  // void resyncTestList() {
  //   APIManager().getMasterTestList().then((value) {
  //     for (var element in value.masterTestList!) {
  //       MasterTestStore().addMasterTest(element);
  //     }
  //   });
  // }

  Widget getCheckboxFieldWidget(String label,
      {bool selectedValue = false,
      double? width = 255,
      void Function(bool?)? onChanged,
      String checkedHint = "",
      String uncheckedHint = ""}) {
    return SizedBox(
      width: width,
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
          Row(
            children: [
              Checkbox.adaptive(value: selectedValue, onChanged: onChanged),
              Text(
                selectedValue ? checkedHint : uncheckedHint,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget getDropDownFieldWidget(String label,
      {String selectedValue = "",
      required List<String> suggestions,
      String? hintText,
      double? width = 255,
      Function(String)? onSelected}) {
    return SizedBox(
      width: width,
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
          Autocomplete<String>(
            initialValue: TextEditingValue(text: selectedValue),
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
              return TextField(
                focusNode: focusNode,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                controller: textEditingController,
                decoration: InputDecoration(
                  hintText: hintText,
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
                ),
              );
            },
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text == '') {
                return const Iterable<String>.empty();
              }
              return suggestions.where((String option) {
                return option
                    .toString()
                    .toLowerCase()
                    .contains(textEditingValue.text.toLowerCase());
              });
            },
            onSelected: onSelected,
          ),
        ],
      ),
    );
  }

  Widget getTextFieldWidget(String label,
      {TextEditingController? controller,
      double? width = 255,
      TextInputType? textInputType,
      List<TextInputFormatter>? textInputFormatter}) {
    return SizedBox(
      width: width,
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
          TextField(
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            controller: controller,
            keyboardType: textInputType,
            inputFormatters: textInputFormatter,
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
        ],
      ),
    );
  }

  String getTitle() {
    if (widget.masterTest == null) {
      return "Add Master Test";
    }

    return "Update Master Test";
  }
}
