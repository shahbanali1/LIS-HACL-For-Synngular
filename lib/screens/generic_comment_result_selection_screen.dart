import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/test_result.dart';
import 'package:lis_desktop_app/storage/master_comment_store.dart';
import 'package:flutter_quill/flutter_quill.dart' as quil;
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';

class GenericCommentResultSelectionScreen extends StatefulWidget {
  final TestResult? testResult;
  const GenericCommentResultSelectionScreen(
      {super.key, required this.testResult});

  @override
  State<GenericCommentResultSelectionScreen> createState() =>
      _GenericCommentResultSelectionScreenState();
}

class _GenericCommentResultSelectionScreenState
    extends State<GenericCommentResultSelectionScreen> {
  quil.QuillController _editorController = quil.QuillController.basic();

  @override
  initState() {
    super.initState();

    if (widget.testResult!.commentJson != null) {
      _editorController = quil.QuillController(
        document:
            quil.Document.fromJson(jsonDecode(widget.testResult!.commentJson!)),
        selection: const TextSelection.collapsed(offset: 0),
      );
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
                    "Update Comment Result ${widget.testResult!.testName.toString()}",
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
                child: getCommentWidget(),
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

                      final html = converter.convert();
                      widget.testResult!.commentJson = jsonEncode(deltaJson);
                      widget.testResult!.commentHtml = html;
                      widget.testResult!.comments = plainText.trim();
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
        Container(
          height: MediaQuery.of(context).size.height - 250,
          decoration: const BoxDecoration(color: Colors.white),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: quil.QuillEditor.basic(
              controller: _editorController,
              readOnly: false, // true for view only mode
            ),
          ),
        ),
      ],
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
