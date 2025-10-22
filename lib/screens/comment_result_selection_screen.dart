import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/test_result.dart';
import 'package:lis_desktop_app/storage/master_comment_store.dart';
import 'package:flutter_quill/flutter_quill.dart' as quil;
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';
import 'package:flutter/src/widgets/table.dart' as table;

class CommentResultSelectionScreen extends StatefulWidget {
  final TestResult? testResult;
  const CommentResultSelectionScreen({super.key, required this.testResult});

  @override
  State<CommentResultSelectionScreen> createState() =>
      _CommentResultSelectionScreenState();
}

class _CommentResultSelectionScreenState
    extends State<CommentResultSelectionScreen> {
  quil.QuillController _editorController = quil.QuillController.basic();

  int _tableRows = 0;
  int _tableColumn = 0;
  TextEditingController noOfRowsController = TextEditingController();
  TextEditingController noOfColumnsController = TextEditingController();
  List<List<String>> _tableData = [];

  @override
  initState() {
    super.initState();

    if (widget.testResult!.resultValueJson != null) {
      _editorController = quil.QuillController(
        document: quil.Document.fromJson(
            jsonDecode(widget.testResult!.resultValueJson!)),
        selection: const TextSelection.collapsed(offset: 0),
      );
    }

    if (widget.testResult!.tableJson != null) {
      _tableData =
          Commonfunctions.instance.jsonToList(widget.testResult!.tableJson!);
      _tableRows = _tableData.length;
      _tableColumn = _tableData[0].length;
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
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    "Update Comment Result ${widget.testResult!.testName!}",
                    style: const TextStyle(color: Colors.white, fontSize: 20),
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
              const Divider(
                color: Colors.white24,
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height - 150,
                child: Row(
                  children: [
                    Expanded(flex: 4, child: getCommentListWidget()),
                    const VerticalDivider(
                      color: Colors.white24,
                    ),
                    Expanded(flex: 6, child: getCommentWidget()),
                  ],
                ),
              ),
              Row(
                children: [
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      final deltaJson =
                          _editorController.document.toDelta().toJson();
                      final converter = QuillDeltaToHtmlConverter(
                        List.castFrom(deltaJson),
                        ConverterOptions.forEmail(),
                      );

                      var plainText = _editorController.document.toPlainText();

                      var html = converter.convert();

                      if (_tableColumn > 0 && _tableRows > 0) {
                        var tableJson =
                            Commonfunctions.instance.listToJson(_tableData);
                        widget.testResult!.tableJson = tableJson;
                        var tableHtml = Commonfunctions.instance
                            .listToHtmlTable(_tableData);
                        html = "$html<br/><br/>$tableHtml";
                      }

                      widget.testResult!.resultValueJson =
                          jsonEncode(deltaJson);
                      widget.testResult!.resultValueHtml = html;
                      widget.testResult!.resultValue = plainText;
                      widget.testResult!.approvedByDoctor = false;
                      widget.testResult!.resultModifyDate =
                          DateTime.now().millisecondsSinceEpoch;
                      widget.testResult!.setSavedOnCrm(false);
                      Navigator.of(context).pop(widget.testResult);
                    },
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      'SAVE',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget getCommentWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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

  Widget getCommentListWidget() {
    var comments = MasterCommentStore()
        .findAllByMasterCommentId(int.tryParse(widget.testResult!.crmTestId!)!);

    if (comments.isEmpty) {
      return const Center(
        child: Text(
          "No Pre Saved Comment Found",
          style: TextStyle(color: Colors.amber, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: comments.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white24),
            color: LisColor.backgroundColorDark,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
              title: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 100,
                ),
                child: Html(
                  shrinkWrap: true,
                  data: comments[index].commentHtml!,
                  style: {
                    "*": Style(color: Colors.white, fontSize: FontSize(12))
                  },
                ),
              ),
              trailing: IconButton(
                onPressed: () {
                  _editorController = quil.QuillController(
                    document: quil.Document.fromJson(
                        jsonDecode(comments[index].commentJson!)),
                    selection: const TextSelection.collapsed(offset: 0),
                  );

                  if (comments[index].tableJson != null) {
                    _tableData = Commonfunctions.instance
                        .jsonToList(comments[index].tableJson!);
                    _tableRows = _tableData.length;
                    _tableColumn = _tableData[0].length;
                  }

                  setState(() {});
                },
                icon: const Icon(
                  Icons.arrow_circle_right,
                  color: LisColor.successColor,
                ),
              )),
        );
      },
    );
  }
}
