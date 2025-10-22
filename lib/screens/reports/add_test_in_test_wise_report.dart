import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class AddTestInTestWiseReport extends StatefulWidget {
  const AddTestInTestWiseReport({
    super.key,
  });

  @override
  State<AddTestInTestWiseReport> createState() =>
      _AddTestInTestWiseReportState();
}

class _AddTestInTestWiseReportState extends State<AddTestInTestWiseReport> {
  MasterTest? _selectedSystemTest;
  final TextEditingController _testNameController = TextEditingController();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              remarkCloseWidget(),
              const Divider(
                color: Colors.white12,
              ),
              const SizedBox(height: 10),
              getAutoCompleteMasterTestsWidget(
                  "Select Test (to which test need to be added in Test Wise Report)"),
              const SizedBox(
                height: 10,
              ),
              getTextFieldWidget("Test Name", controller: _testNameController),
              const SizedBox(height: 40),
              buttonContainerView(),
            ],
          ),
        ),
      ),
    );
  }

  String _displayStringForOption(MasterTest option) =>
      "${option.testName.toString()} (${option.crmTestId.toString()})";

  final List<MasterTest> _testOptions = MasterTestStore().getAll();

  String getInitialTextSuggestion() {
    if (_selectedSystemTest != null) {
      return "${_selectedSystemTest!.testName} (${_selectedSystemTest!.crmTestId})";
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
      width: 450,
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
                        _testNameController.text = "";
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
              _testNameController.text =
                  _selectedSystemTest!.testName.toString();
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  Widget getTextFieldWidget(String label,
      {TextEditingController? controller,
      double? width = 450,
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

  Widget remarkCloseWidget() {
    return Row(
      children: [
        const Text(
          "Add Test in Test Wise Report",
          style: TextStyle(color: LisColor.colorWhite),
        ),
        const Spacer(),
        IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(
              Icons.close,
              color: LisColor.colorRed,
            )),
      ],
    );
  }

  Widget buttonContainerView() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 30.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 35,
                  width: 130,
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
                  width: 20,
                ),
                SizedBox(
                  height: 35,
                  width: 130,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      "ADD",
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      validateAndSaveComment();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  validateAndSaveComment() {
    if (_selectedSystemTest == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select master test form dropdown");
      return;
    } else if (_testNameController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Test Name Should not empty");
      return;
    } else {
      Commonfunctions.instance.confirmationDialogYesNo(
          context, "Are you sure? You want to add selected Test", () {
        APIManager()
            .addTestInTestWiseReport(_selectedSystemTest!.crmTestId.toString(),
                _testNameController.text.trim())
            .then((value) {
          if (value.statusCode == 1) {
            Commonfunctions.instance.showDialogOk(
                context, "Test added successfully", onOkClick: () {
              Navigator.pop(context, 1);
            });
          } else if (value.statusCode == 2) {
            Commonfunctions.instance.showDialogOk(
                context, "This test is already added", onOkClick: () {
              Navigator.pop(context);
            });
          } else {
            Commonfunctions.instance.showDialogOk(context,
                "Unable to add test. Please try again. Contact system administrator if the issue persist");
          }
        }).catchError((error) {
          Commonfunctions.instance.showDialogOk(context,
              "Unable to add test. Please try again. Contact system administrator if the issue persist");
        }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
                context,
                "Unable to add test. Please try again. Contact system administrator if the issue persist\n\n$error"));
      }, null);
    }
  }
}
