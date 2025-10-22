import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/models/test_value_range.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class AddManualTestRange extends StatefulWidget {
  final MasterTest masterTest;
  const AddManualTestRange({super.key, required this.masterTest});

  @override
  State<AddManualTestRange> createState() => _AddManualTestRangeState();
}

class _AddManualTestRangeState extends State<AddManualTestRange> {
  List<TestValueRange> ranges = [];

  final _ageFrom = TextEditingController();
  final _ageTo = TextEditingController();

  final _displayReadingMale = TextEditingController();
  final _displayReadingFemale = TextEditingController();

  final _normalFromMale = TextEditingController();
  final _normalToMale = TextEditingController();

  final _normalFromFemale = TextEditingController();
  final _normalToFemale = TextEditingController();

  final _criticalMinMale = TextEditingController();
  final _criticalMaxMale = TextEditingController();

  final _criticalMinFemale = TextEditingController();
  final _criticalMaxFemale = TextEditingController();

  final _technique = TextEditingController();
  final _unit = TextEditingController();
  final _description = TextEditingController();
  final _oem = TextEditingController();

  TestValueRange? selectedvalueRange;
  int selectedvalueRangeIndex = -1;

  @override
  void initState() {
    super.initState();

    if (widget.masterTest.testValueRange != null &&
        widget.masterTest.testValueRange!.isNotEmpty) {
      ranges = [];
      ranges.addAll(widget.masterTest.testValueRange!);
    }

    if (widget.masterTest.unit != null &&
        widget.masterTest.unit.toString().isNotEmpty) {
      _unit.text = widget.masterTest.unit.toString();
    }
    if (widget.masterTest.technique != null &&
        widget.masterTest.technique.toString().isNotEmpty) {
      _technique.text = widget.masterTest.technique.toString();
    }
    if (widget.masterTest.description != null &&
        widget.masterTest.description.toString().isNotEmpty) {
      _description.text = widget.masterTest.description.toString();
    }
    if (widget.masterTest.oem != null &&
        widget.masterTest.oem.toString().isNotEmpty) {
      _oem.text = widget.masterTest.oem.toString();
    }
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
          padding: const EdgeInsets.all(18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Configure test ranges for ${widget.masterTest.testName!}",
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const Divider(
                color: Colors.white30,
              ),
              const SizedBox(
                height: 20,
              ),
              getHeader(),
              if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
                getRangeHeader(),
              const SizedBox(
                height: 20,
              ),
              const Divider(
                color: Colors.white30,
              ),
              getTable(),
              const Divider(
                color: Colors.white30,
              ),
              getButtonWidget()
            ],
          ),
        ),
      ),
    );
  }

  Widget getButtonWidget() {
    return SizedBox(
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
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
            visible: SharedPreferenceData().getRoleCode() == LisConstants.admin,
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
                  addTestValidation();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  addTestValidation() {
    if (_unit.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter unit.");
    } else if (_technique.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter technique.");
    } else if (_description.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter description.");
    } else if (_oem.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter Card/Kit/ReAgent value.");
    }
    // else if (ranges.isEmpty) {
    //   Commonfunctions.instance
    //       .showDialogOk(context, "Please fill and add all ranges.");
    // }
    else {
      saveTestData();
    }
  }

  Widget getRangeHeader() {
    return Column(
      children: [
        const Divider(
          color: Colors.white30,
        ),
        const SizedBox(
          height: 20,
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          alignment: WrapAlignment.start,
          runAlignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            getTextFieldWidget(
              "Age (days) From",
              width: 120,
              controller: _ageFrom,
              textInputType: TextInputType.number,
              textInputFormatter: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
            ),
            getTextFieldWidget(
              "Age (days) To",
              width: 120,
              controller: _ageTo,
              textInputType: TextInputType.number,
              textInputFormatter: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
            ),
            const VerticalDivider(
              width: 2,
              color: Colors.white,
            ),
            getTextFieldWidget(
              "Display Reading (M)",
              width: 140,
              controller: _displayReadingMale,
            ),
            getTextFieldWidget(
              "Display Reading (F)",
              width: 140,
              controller: _displayReadingFemale,
            ),
            const VerticalDivider(
              width: 2,
              color: Colors.white,
            ),
            getTextFieldWidget("Normal From (M)",
                width: 122,
                controller: _normalFromMale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            getTextFieldWidget("Normal To (M)",
                width: 120,
                controller: _normalToMale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            const VerticalDivider(
              width: 2,
              color: Colors.white,
            ),
            getTextFieldWidget("Normal From (F)",
                width: 120,
                controller: _normalFromFemale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            getTextFieldWidget("Normal To (F)",
                width: 120,
                controller: _normalToFemale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            const VerticalDivider(
              width: 2,
              color: Colors.white,
            ),
            getTextFieldWidget("Critial Low (M)",
                width: 120,
                controller: _criticalMinMale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            getTextFieldWidget("Critial High (M)",
                width: 120,
                controller: _criticalMaxMale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            const VerticalDivider(
              width: 2,
              color: Colors.white,
            ),
            getTextFieldWidget("Critial Low (F)",
                width: 120,
                controller: _criticalMinFemale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            getTextFieldWidget("Critial High (F)",
                width: 120,
                controller: _criticalMaxFemale,
                textInputFormatter: [
                  Commonfunctions.instance
                      .getDecimalAndMinusTextInputFormatter()
                ]),
            const VerticalDivider(
              width: 2,
              color: Colors.white,
            ),
            IconButton(
                iconSize: 32,
                onPressed: () {
                  addRangeValidation();
                },
                icon: const Icon(
                  Icons.add_box_sharp,
                  color: LisColor.successColor,
                ))
          ],
        ),
      ],
    );
  }

  // Old code for range validation

  addRangeValidation() {
    if (_ageFrom.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter age from in days");
    } else if (_ageTo.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter age to in days");
    } else if (_displayReadingMale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter display reading male");
    } else if (_displayReadingFemale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter display reading female");
    } else if (_normalFromMale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter normal from male");
    } else if (_normalToMale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter normal to male");
    } else if (_normalFromFemale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter normal from female");
    } else if (_normalToFemale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter normal to female");
    } else if (_criticalMinMale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter critical low male");
    } else if (_criticalMaxMale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter critical high male");
    } else if (_criticalMinFemale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter critical low female");
    } else if (_criticalMaxFemale.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter critical high female");
    }
    // 🔹 Additional Range Validations
    else {
      final double normalFromMale =
          double.tryParse(_normalFromMale.text.trim()) ?? 0;
      final double normalToMale =
          double.tryParse(_normalToMale.text.trim()) ?? 0;
      final double criticalMinMale =
          double.tryParse(_criticalMinMale.text.trim()) ?? 0;
      final double criticalMaxMale =
          double.tryParse(_criticalMaxMale.text.trim()) ?? 0;

      final double normalFromFemale =
          double.tryParse(_normalFromFemale.text.trim()) ?? 0;
      final double normalToFemale =
          double.tryParse(_normalToFemale.text.trim()) ?? 0;
      final double criticalMinFemale =
          double.tryParse(_criticalMinFemale.text.trim()) ?? 0;
      final double criticalMaxFemale =
          double.tryParse(_criticalMaxFemale.text.trim()) ?? 0;

      if (criticalMinMale >= normalFromMale) {
        Commonfunctions.instance.showDialogOk(
            context, "Critical low male should be less than normal from male");
      } else if (criticalMaxMale <= normalToMale) {
        Commonfunctions.instance.showDialogOk(context,
            "Critical high male should be greater than normal to male");
      } else if (criticalMinFemale >= normalFromFemale) {
        Commonfunctions.instance.showDialogOk(context,
            "Critical low female should be less than normal from female");
      } else if (criticalMaxFemale <= normalToFemale) {
        Commonfunctions.instance.showDialogOk(context,
            "Critical high female should be greater than normal to female");
      } else {
        addRangeToTable();
      }
    }
  }

  // Old code for range validation

  // addRangeValidation() {
  //   if (_ageFrom.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter age from in days");
  //   } else if (_ageTo.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter age to in days");
  //   } else if (_displayReadingMale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter display reading male");
  //   } else if (_displayReadingFemale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter display reading female");
  //   } else if (_normalFromMale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter normal from male");
  //   } else if (_normalToMale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter normal to male");
  //   } else if (_normalFromFemale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter normal from female");
  //   } else if (_normalToFemale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter normal to female");
  //   } else if (_criticalMinMale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter critical low male");
  //   } else if (_criticalMaxMale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter critical high male");
  //   } else if (_criticalMinFemale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter critical low female");
  //   } else if (_criticalMaxFemale.text.trim().isEmpty) {
  //     Commonfunctions.instance
  //         .showDialogOk(context, "Please enter critical high female");
  //   } else {
  //     addRangeToTable();
  //   }
  // }

  void addRangeToTable() {
    if (selectedvalueRange != null) {
      ranges.removeWhere((element) => element == selectedvalueRange);
      selectedvalueRangeIndex = -1;
      selectedvalueRange = TestValueRange();
      //removeRange(selectedvalueRangeIndex, selectedvalueRange!);
    }
    var valueRange = TestValueRange();
    valueRange.ageFromInDays = int.tryParse(_ageFrom.text);
    valueRange.ageToInDays = int.tryParse(_ageTo.text);

    valueRange.displayRegardingMale = _displayReadingMale.text;
    valueRange.displayRegardingFemale = _displayReadingFemale.text;

    valueRange.maleNormalFrom = double.tryParse(_normalFromMale.text);
    valueRange.maleNormalTo = double.tryParse(_normalToMale.text);

    valueRange.femaleNormalFrom = double.tryParse(_normalFromFemale.text);
    valueRange.femaleNormalTo = double.tryParse(_normalToFemale.text);

    valueRange.maleCriticalMin = double.tryParse(_criticalMinMale.text);
    valueRange.maleCriticalMax = double.tryParse(_criticalMaxMale.text);

    valueRange.femaleCriticalMin = double.tryParse(_criticalMinFemale.text);
    valueRange.femaleCriticalMax = double.tryParse(_criticalMaxFemale.text);

    setState(() {
      ranges.add(valueRange);
      clearRangesValue();
    });
  }

  void clearRangesValue() {
    _ageFrom.text = "";
    _ageTo.text = "";

    _displayReadingMale.text = "";
    _displayReadingFemale.text = "";

    _normalFromMale.text = "";
    _normalToMale.text = "";
    _normalFromFemale.text = "";
    _normalToFemale.text = "";

    _criticalMinMale.text = "";
    _criticalMaxMale.text = "";

    _criticalMinFemale.text = "";
    _criticalMaxFemale.text = "";
  }

  bool isPairValid(String a, String b) {
    if (a.trim().isNotEmpty && b.trim().isNotEmpty && a == b) {
      return false;
    }
    return true;
  }

  int getValidityNumber(String a, String b) {
    if (a.trim().isNotEmpty && b.trim().isNotEmpty && a == b) {
      return 1000;
    }

    var val = 0;

    if (isIntValue(a)) {
      val = val + 1;
    }

    if (isIntValue(b)) {
      val = val + 1;
    }

    return val;
  }

  bool isIntValue(String? input, {int def = -1}) {
    int? val = int.tryParse(input.toString());
    if (val == null) {
      return false;
    }

    return true;
  }

  Widget getHeader() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        getTextFieldWidget("Unit", controller: _unit),
        getTextFieldWidget("Technique", controller: _technique),
        getTextFieldWidget("Description", controller: _description),
        getTextFieldWidget("Card/Kit/ReAgent", controller: _oem)
      ],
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

  List<DataColumn> get _columns {
    return [
      const DataColumn(
        label: Text(
          'S. No',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Age (days)\nFrom',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Age (days)\nTo',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Display Reading\n(M)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Display Reading\n(F)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Normal From\n(M)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Normal To\n(M)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Normal From\n(F)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Normal To\n(F)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Critial Below\n(M)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Critical Above\n(M)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Critial Below\n(F)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Critical Above\n(F)',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ),
      if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
        const DataColumn(
          label: Text(
            'Delete',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
    ];
  }

  void saveTestData() {
    widget.masterTest.technique = _technique.text;
    widget.masterTest.unit = _unit.text;
    widget.masterTest.description = _description.text;
    widget.masterTest.oem = _oem.text;
    widget.masterTest.testValueRange = ranges;

    APIManager().updateMasterTest(widget.masterTest).then((value) {
      if (value.statusCode == 1) {
        MasterTestStore().addMasterTest(widget.masterTest);
        Commonfunctions.instance.showDialogOk(context, "Test saved",
            onOkClick: () {
          Navigator.of(context).pop();
        });
      } else {
        Commonfunctions.instance.showDialogOk(
          context,
          "Unable to save test details. Please try again or contact admin",
        );
      }
    });
  }

  onDeleteClick(int index, TestValueRange valueRange) {
    Commonfunctions.instance.confirmationDialogYesNo(
        context, "Are you sure to delete the ranges?", () {
      removeRange(index, valueRange);
      ranges.remove(valueRange);
    }, null);
  }

  onEditclick(int index, TestValueRange valueRange) {
    selectedvalueRange = valueRange;
    selectedvalueRangeIndex = index;
    setRangesValue(valueRange);
  }

  void setRangesValue(TestValueRange valueRange) {
    _ageFrom.text = valueRange.ageFromInDays.toString();
    _ageTo.text = valueRange.ageToInDays.toString();

    _displayReadingMale.text = valueRange.displayRegardingMale.toString();
    _displayReadingFemale.text = valueRange.displayRegardingFemale.toString();

    _normalFromMale.text = valueRange.maleNormalFrom.toString();
    _normalToMale.text = valueRange.maleNormalTo.toString();

    _normalFromFemale.text = valueRange.femaleNormalFrom.toString();
    _normalToFemale.text = valueRange.femaleNormalTo.toString();

    _criticalMinMale.text = valueRange.maleCriticalMin.toString();
    _criticalMaxMale.text = valueRange.maleCriticalMax.toString();

    _criticalMinFemale.text = valueRange.femaleCriticalMin.toString();
    _criticalMaxFemale.text = valueRange.femaleCriticalMax.toString();
  }

  removeRange(int index, TestValueRange valueRange) {
    APIManager()
        .removeTestRange(
            widget.masterTest.testValueRange![index].lisTestNormalId.toString())
        .then((value) {
      if (value.statusCode == LisDimens.successCode) {
        setState(() {
          ranges.remove(valueRange);
        });
      } else {
        Commonfunctions.instance.showDialogOk(
            context, "Unable to remove range please try again leter.");
      }
    });
  }

  Widget getTable() {
    var datasource = TestValueRangeDataSource(
      context,
      ranges,
      onDelete: (index, value) {
        onDeleteClick(index, value);
      },
      onEdit: (index, value) {
        onEditclick(index, value);
      },
    );
    return Expanded(
      child: PaginatedDataTable2(
        headingRowColor: MaterialStateColor.resolveWith(
            (states) => const Color.fromARGB(255, 37, 50, 66)),
        horizontalMargin: 20,
        checkboxHorizontalMargin: 12,
        columnSpacing: 0,
        headingRowHeight: 40,
        wrapInCard: false,
        columns: _columns,
        source: datasource,
        rowsPerPage: 99,
        hidePaginator: true,
        renderEmptyRowsInTheEnd: false,
      ),
    );
  }
}

class TestValueRangeDataSource extends DataTableSource {
  final BuildContext context;
  final List<TestValueRange> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;
  final Function(int index, TestValueRange value)? onDelete;
  final Function(int index, TestValueRange value)? onEdit;

  TestValueRangeDataSource(this.context, this.dataHolder,
      {this.onDelete, this.onEdit});

  void sort<T>(
      Comparable<T> Function(TestValueRange d) getField, bool ascending) {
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
        DataCell(
          Text(
            (index + 1).toString(),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.ageFromInDays.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.ageToInDays.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.displayRegardingMale),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.displayRegardingFemale),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.maleNormalFrom.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.maleNormalTo.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.femaleNormalFrom.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.femaleNormalTo.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.maleCriticalMin.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.maleCriticalMax.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.femaleCriticalMin.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        DataCell(
          Text(
            stringNullCheck(dh.femaleCriticalMax.toString()),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
          DataCell(Row(
            children: [
              IconButton(
                  onPressed: () {
                    if (onEdit != null) {
                      onEdit!(index, dh);
                    }
                  },
                  icon: Icon(
                    Icons.edit_note,
                    color: Colors.yellowAccent.shade700,
                  )),
              IconButton(
                  onPressed: () {
                    if (onDelete != null) {
                      onDelete!(index, dh);
                    }
                  },
                  icon: const Icon(
                    Icons.remove_circle,
                    color: LisColor.errorColor,
                  )),
            ],
          )),
      ],
    );
  }

  String stringNullCheck(String? input) {
    if (input == null) {
      return "";
    }

    return input;
  }

  @override
  int get rowCount => dataHolder.length;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}
