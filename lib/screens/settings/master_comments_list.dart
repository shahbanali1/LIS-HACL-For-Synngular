import 'dart:convert';

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/master_comment_model.dart';
import 'package:lis_desktop_app/models/master_comments.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/master_comment_store.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/widgets/page_controller.dart';
import 'package:flutter_quill/flutter_quill.dart' as quil;
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';
import 'package:flutter/src/widgets/table.dart' as table;

class MasterCommentsListScreen extends StatefulWidget {
  const MasterCommentsListScreen({super.key});

  @override
  State<MasterCommentsListScreen> createState() =>
      _MasterCommentsListScreenState();
}

class _MasterCommentsListScreenState extends State<MasterCommentsListScreen> {
  PaginatorController? _paginatorController;
  quil.QuillController _editorController = quil.QuillController.basic();
  String selectedMasterCommentId = "";
  MasterTest? _selectedSystemTest;
  bool isFromEditComment = false;
  int _tableRows = 0;
  int _tableColumn = 0;
  TextEditingController noOfRowsController = TextEditingController();
  TextEditingController noOfColumnsController = TextEditingController();
  List<List<String>> _tableData = [];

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
                    "Master Comments List",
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
                        future: APIManager().getAllMasterTestComment(),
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
                    getCommentWidget(),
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

  String _displayStringForOption(MasterTest option) =>
      "${option.testName.toString()} (${option.crmTestId.toString()})";

  final List<MasterTest> _testOptions = MasterTestStore().getAll();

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

  Widget getCommentWidget() {
    return Expanded(
      flex: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              getAutoCompleteMasterTestsWidget(
                  "Select Test (to which the comment to be added)"),
              const SizedBox(
                height: 10,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),
          const Divider(
            thickness: .5,
            color: Colors.white54,
          ),
          Row(
            children: [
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
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: InkResponse(
                  radius: 16,
                  onTap: () {
                    _showTableDialog(context);
                  },
                  child: const Icon(Icons.grid_on),
                ),
              )
            ],
          ),
          const SizedBox(
            height: 16,
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 400),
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
          ),
          const Divider(
            height: 1,
          ),
          if (_tableColumn > 0 && _tableRows > 0)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * .2,
              ),
              child: SingleChildScrollView(
                child: createTable(_tableRows, _tableColumn),
              ),
            ),
        ],
      ),
    );
  }

  void _showTableDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Create Table',
            style: TextStyle(
              color: LisColor.colorWhite,
              fontSize: 18,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Rows",
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(
                    width: 75,
                    height: 50,
                    child: TextField(
                      cursorColor: Colors.white,
                      style: const TextStyle(color: Colors.white),
                      controller: noOfRowsController,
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
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 8,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Columns",
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(
                    width: 75,
                    height: 50,
                    child: TextField(
                      cursorColor: Colors.white,
                      style: const TextStyle(color: Colors.white),
                      controller: noOfColumnsController,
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
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            Visibility(
              visible: _tableRows > 0 && _tableColumn > 0,
              child: TextButton(
                onPressed: () {
                  _tableColumn = 0;
                  _tableRows = 0;
                  noOfColumnsController.text = "";
                  noOfRowsController.text = "";
                  _tableData.clear();
                  Navigator.of(context).pop();
                  setState(() {});
                },
                child: const Text(
                  'DELETE TABLE',
                  style: TextStyle(
                    color: LisColor.errorColor,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: LisColor.errorColor,
                  fontSize: 14,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                if (noOfRowsController.text.isEmpty) {
                  Commonfunctions.instance
                      .showDialogOk(context, "Please enter no of rows");
                } else if (noOfColumnsController.text.isEmpty) {
                  Commonfunctions.instance
                      .showDialogOk(context, "Please enter no of columns");
                } else {
                  _tableRows = int.parse(noOfRowsController.text);
                  _tableColumn = int.parse(noOfColumnsController.text);
                  Navigator.of(context).pop();
                  setState(() {});
                }
              },
              child: const Text(
                'CREATE',
                style: TextStyle(
                  color: LisColor.infoColor,
                  fontSize: 14,
                ),
              ),
            ),
          ],
          backgroundColor: LisColor.backgroundColorDark,
          elevation: 4.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        );
      },
    );
  }

  String getTableConentedAtCell(int r, int c) {
    if (_tableData.length > r) {
      if (_tableData[r].length > c) {
        return _tableData[r][c];
      }
    }
    return "";
  }

  Widget createTable(int rows, int columns) {
    List<table.TableRow> tableRows = [];
    _tableData = List.generate(rows,
        (r) => List.generate(columns, (c) => getTableConentedAtCell(r, c)));

    for (int i = 0; i < rows; i++) {
      List<Widget> rowChildren = [];

      for (int j = 0; j < columns + 1; j++) {
        if (j == 0) {
          rowChildren.add(
            table.TableCell(
              child: Container(
                alignment: Alignment.center,
                color: Colors.white60,
                width: 30,
                height: 42,
                child: Text(
                  (i + 1).toString(),
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ),
          );
          continue;
        }
        rowChildren.add(
          table.TableCell(
            child: Theme(
              data: ThemeData(
                hoverColor: Colors.transparent, // Remove the hover color here
              ),
              child: TextField(
                maxLines: null,
                cursorColor: Colors.black,
                style: const TextStyle(color: Colors.black),
                controller: TextEditingController(
                    text: _tableData.length > i
                        ? _tableData[i].length > j - 1
                            ? _tableData[i][j - 1]
                            : ""
                        : ""),
                onChanged: (value) {
                  _tableData[i][j - 1] = value;
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: EdgeInsets.all(15),
                ),
              ),
            ),
          ),
        );
      }

      tableRows.add(
        table.TableRow(
          children: rowChildren,
        ),
      );
    }

    return Container(
      color: Colors.white,
      child: Table(
          border: TableBorder.all(),
          children: tableRows,
          columnWidths: const <int, TableColumnWidth>{
            0: FixedColumnWidth(30),
          }),
    );
  }

  Widget buttonContainer() {
    return isFromEditComment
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
                    isFromEditComment = false;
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
                      validateAndUpdateComment();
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
                  validateAndSaveComment();
                },
              ),
            ),
          );
  }

  validateAndUpdateComment() {
    if (_selectedSystemTest == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select master test form dropdown");
      return;
    } else if (_editorController.document.isEmpty()) {
      Commonfunctions.instance
          .showDialogOk(context, "Please write comment before save");
      return;
    } else {
      if (selectedMasterCommentId.isNotEmpty) {
        Commonfunctions.instance.confirmationDialogYesNo(
            context, "Are you sure you want to update selected comment", () {
          updateComment(selectedMasterCommentId);
        }, null);
      }
    }
  }

  validateAndSaveComment() {
    if (_selectedSystemTest == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select master test form dropdown");
      return;
    } else if (_editorController.document.isEmpty()) {
      Commonfunctions.instance
          .showDialogOk(context, "Please write comment before save");
      return;
    } else {
      Commonfunctions.instance.confirmationDialogYesNo(
          context, "Are you sure? You want to save comment", () {
        final deltaJson = _editorController.document.toDelta().toJson();
        final converter = QuillDeltaToHtmlConverter(
          List.castFrom(deltaJson),
          ConverterOptions.forEmail(),
        );

        var html = converter.convert();
        String? tableJson;

        if (_tableColumn > 0 && _tableRows > 0) {
          var tableHtml = Commonfunctions.instance.listToHtmlTable(_tableData);
          html = "$html<br/><br/>$tableHtml";
          tableJson = Commonfunctions.instance.listToJson(_tableData);
        }

        APIManager()
            .addMasterTestComment(
                html,
                jsonEncode(deltaJson),
                _editorController.document.toPlainText(),
                int.parse(_selectedSystemTest!.crmTestId.toString()),
                tableJson)
            .then((value) {
          if (value.statusCode == 1) {
            // MasterComment masterComments = MasterComment(
            //     commentHtml: html,
            //     commentJson: jsonEncode(deltaJson),
            //     commentPlan: _editorController.document.toPlainText(),
            //     crmTestId: int.parse(
            //       _selectedSystemTest!.crmTestId.toString(),
            //     ),
            //     masterCommentId: value.masterCommentId,
            //     tableJson: tableJson);
            // MasterCommentStore().addMasterComment(masterComments);
            Commonfunctions.instance.showDialogOk(context, "Comment saved");
            _clearInputFields();
          } else {
            Commonfunctions.instance.showDialogOk(context,
                "Unable to add comment. Please try again. Contact system administrator if the issue persist");
          }
        }).catchError((error) {
          Commonfunctions.instance.showDialogOk(context,
              "Unable to add comment. Please try again. Contact system administrator if the issue persist");
        }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
                context,
                "Unable to add comment. Please try again. Contact system administrator if the issue persist\n\n$error"));
      }, null);
    }
  }

  void _clearInputFields() {
    _editorController.clear();

    setState(() {
      _selectedSystemTest = null;
    });
  }

  removeComment(String masterCommentId) {
    APIManager().removeMasterComment(masterCommentId).then((value) {
      if (value.statusCode == LisDimens.successCode) {
        //MasterCommentStore().removeComment(masterCommentId);
        setState(() {});
      } else {
        Commonfunctions.instance.showDialogOk(
            context, "Unable to remove this comment please try again later");
      }
    }).catchError((error) {
      Commonfunctions.instance.showDialogOk(context,
          "Unable to remove comment. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
        context,
        "Unable to remove comment. Please try again. Contact system administrator if the issue persist\n\n$error"));
  }

  updateComment(String masterCommentId) {
    final deltaJson = _editorController.document.toDelta().toJson();
    final converter = QuillDeltaToHtmlConverter(
      List.castFrom(deltaJson),
      ConverterOptions.forEmail(),
    );

    var html = converter.convert();

    String? tableJson;

    if (_tableColumn > 0 && _tableRows > 0) {
      var tableHtml = Commonfunctions.instance.listToHtmlTable(_tableData);
      html = "$html<br/><br/>$tableHtml";
      tableJson = Commonfunctions.instance.listToJson(_tableData);
    }

    APIManager()
        .updateMasterTestComment(
            html,
            jsonEncode(deltaJson),
            _editorController.document.toPlainText(),
            masterCommentId,
            tableJson)
        .then((value) {
      if (value.statusCode == LisDimens.successCode) {
        // MasterComment masterComments = MasterComment(
        //     commentHtml: html,
        //     commentJson: jsonEncode(deltaJson),
        //     commentPlan: _editorController.document.toPlainText(),
        //     crmTestId: int.parse(
        //       _selectedSystemTest!.crmTestId.toString(),
        //     ),
        //     masterCommentId: masterCommentId,
        //     tableJson: tableJson);
        // MasterCommentStore().addMasterComment(masterComments);
        _clearInputFields();
        isFromEditComment = false;
        Commonfunctions.instance.showDialogOk(context, "Comment updated");
      } else {
        Commonfunctions.instance.showDialogOk(
            context, "Unable to edit this comment please try again later");
      }
    }).catchError((error) {
      Commonfunctions.instance.showDialogOk(context,
          "Unable to update comment. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
            context,
            "Unable to update comment. Please try again. Contact system administrator if the issue persist \n\n$error"));
  }

  onEditClick(MasterComment comment) {
    var masterTest =
        MasterTestStore().findByCrmTestId(comment.crmTestId!.toString());

    selectedMasterCommentId = comment.masterCommentId.toString();

    if (masterTest.crmTestId != "-1") {
      _selectedSystemTest = masterTest;
    }

    _editorController = quil.QuillController(
      document: quil.Document.fromJson(jsonDecode(comment.commentJson!)),
      selection: const TextSelection.collapsed(offset: 0),
    );

    var tableJson = comment.tableJson;

    if (tableJson != null && tableJson.isNotEmpty) {
      _tableData = Commonfunctions.instance.jsonToList(tableJson);
      _tableRows = _tableData.length;
      _tableColumn = _tableData[0].length;
    }

    isFromEditComment = true;
    setState(() {});
  }

  onDeleteClick(MasterComment comment) {
    Commonfunctions.instance.confirmationDialogYesNo(
        context, "Are you sure to remove the comment?", () {
      removeComment(comment.masterCommentId!);
    }, null);
  }

  Widget getDataTable(MasterCommentModel masterCommentModel) {
    List<MasterComment> masterCommentList = [];

    masterCommentList = masterCommentModel.masterComments!;
    masterCommentList = filterBySelectedTest(masterCommentList);
    var datasource = MasterCommentDataSource(context, masterCommentList,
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

  List<MasterComment> filterBySelectedTest(List<MasterComment> commentList) {
    if (_selectedSystemTest == null) {
      return commentList;
    }

    List<MasterComment> filteredList = [];
    for (MasterComment p in commentList) {
      MasterComment mc =
          MasterCommentStore().findByMasterCommentId(p.crmTestId!);
      if (mc.crmTestId.toString() == _selectedSystemTest!.crmTestId) {
        filteredList.add(p);
      }
    }
    if (filteredList.isEmpty) {
      return commentList;
    } else {
      return filteredList;
    }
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
          'Comment',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      const DataColumn(
        label: Text(
          'Test Name',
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

class MasterCommentDataSource extends DataTableSource {
  final BuildContext context;
  final List<MasterComment> dataHolder;
  // Add row tap handlers and show snackbar
  bool hasRowTaps = false;
  // Override height values for certain rows
  bool hasRowHeightOverrides = false;
  // Color each Row by index's parity
  bool hasZebraStripes = true;
  final void Function(MasterComment)? onEditClick;
  final void Function(MasterComment)? onDeleteClick;

  MasterCommentDataSource(this.context, this.dataHolder,
      {this.onEditClick, this.onDeleteClick});

  void sort<T>(
      Comparable<T> Function(MasterComment d) getField, bool ascending) {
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
          dh.commentPlan!,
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
