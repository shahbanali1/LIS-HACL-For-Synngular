import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/widgets/progress_dialog.dart';
import 'package:path_provider/path_provider.dart';
//import 'dart:html' as html;

class PatientHistoryDialog extends StatefulWidget {
  final Patient patient;
  const PatientHistoryDialog({super.key, required this.patient});

  @override
  State<PatientHistoryDialog> createState() =>
      _PatientHistoryDialogScreenState();
}

class _PatientHistoryDialogScreenState extends State<PatientHistoryDialog> {
  final ScrollController remarkScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                historyCloseWidget(),
                const Divider(
                  color: Colors.white12,
                ),
                const SizedBox(height: 10),
                remarklistView(widget.patient.bookingAttachmentId!),
                const Divider(
                  color: Colors.white12,
                ),
                ElevatedButton(
                  style: LisStyles.submitButtonStyleGreen,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    "Close",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget historyCloseWidget() {
    return Row(
      children: [
        const Text(
          "Booking Remark History",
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

  Widget remarklistView(List<String> remarkList) {
    return Column(
      children: [
        Visibility(
          visible: widget.patient.bookingRemark != null,
          child: Text(widget.patient.bookingRemark.toString(),
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ),
        const SizedBox(height: 10),
        Scrollbar(
          controller: remarkScrollController,
          child: remarkList.isEmpty
              ? const Center(
                  child: Text(
                    "No Remark history found",
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  controller: remarkScrollController,
                  itemCount: remarkList.length,
                  itemBuilder: (context, index) {
                    return getRemarkItems(remarkList[index], index + 1);
                  }),
        ),
      ],
    );
  }

  Widget getRemarkItems(String attachmentId, int index) {
    return Container(
      color: LisColor.backgroundColorLight,
      padding: const EdgeInsets.all(
        8,
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$index - Attachedment",
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          IconButton(
              onPressed: () {
                downloadFile(attachmentId);
              },
              icon: const Icon(
                Icons.image,
                color: LisColor.infoColor,
                size: 18,
              ))
        ],
      ),
    );
  }

  void downloadFile(String attachmentId) {
    ProgressDialog progressDialog = ProgressDialog(context);
    progressDialog.show();

    APIManager().downloadBookingAttachment(attachmentId).then((value) {
      progressDialog.hide();
      try {
        if (value.statusCode == 1) {
          var ext = value.documentType ?? "";
          if (ext.toLowerCase().contains("png") ||
              ext.toLowerCase().contains("jpg") ||
              ext.toLowerCase().contains("jpeg")) {
            saveImageFromBase64String(value.documentData!).then((file) {
              openFileInDefaultApp(file.path);
            });
          } else if (ext.toLowerCase().contains("pdf")) {
            savePdfFromBase64String(value.documentData!).then((file) {
              openFileInDefaultApp(file.path);
            });
          }

          setState(() {});
        } else {
          Commonfunctions.instance
              .showDialogOk(context, LisString.errorMessageOnAPICalledFailed);
        }
      } on Exception catch (e) {
        // Handle network exceptions here
        print('Exception occurred: $e');
        Commonfunctions.instance.showDialogOk(
            context, 'An error occurred while downloading the file.');
      }
    });
  }

  Future<File> saveImageFromBase64String(String base64String) async {
    final bytes = base64.decode(base64String);
    if (kIsWeb) {
      final appDir = await getApplicationDocumentsDirectory();
      final imageFile = File('${appDir.path}/image.png');
      await imageFile.writeAsBytes(bytes);
      return imageFile;

      // final blob = html.Blob([bytes], '/image.png');
      // final url = html.Url.createObjectUrlFromBlob(blob);
      // final anchor = html.document.createElement('a') as html.AnchorElement
      //   ..href = url
      //   ..download = '/image.png';
      // html.document.body!.append(anchor);
      // anchor.click();
      // html.Url.revokeObjectUrl(url);

      // return File(anchor.href!);

      // return File.fromUri(Uri.dataFromBytes(bytes, mimeType: 'image/png'));
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      final imageFile = File('${appDir.path}/image.png');
      await imageFile.writeAsBytes(bytes);
      return imageFile;
    }
  }

  Future<File> savePdfFromBase64String(String base64String) async {
    final bytes = base64.decode(base64String);
    if (kIsWeb) {
      final appDir = await getApplicationDocumentsDirectory();
      final pdfFile = File('${appDir.path}/attachment.pdf');
      await pdfFile.writeAsBytes(bytes);
      return pdfFile;

      // final blob = html.Blob([bytes], 'application/pdf');
      // final url = html.Url.createObjectUrlFromBlob(blob);
      // final anchor = html.document.createElement('a') as html.AnchorElement
      //   ..href = url
      //   ..download = 'attachment.pdf';
      // html.document.body!.append(anchor);
      // anchor.click();
      // html.Url.revokeObjectUrl(url);

      // return File(anchor.href!);

      // final directoryPath = html.window.location.pathname;
      // final pdfFile = File('$directoryPath/attachment.pdf');
      // await pdfFile.writeAsBytes(bytes);
      // return pdfFile;
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      final pdfFile = File('${appDir.path}/attachment.pdf');
      await pdfFile.writeAsBytes(bytes);
      return pdfFile;
    }
  }

  void openFileInDefaultApp(String filePath) async {
    if (await File(filePath).exists()) {
      if (Platform.isWindows) {
        await Process.run('start', [filePath], runInShell: true);
      } else if (Platform.isMacOS) {
        await Process.run('open', [filePath]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [filePath]);
      } else if (kIsWeb) {
        //html.window.open(filePath, '_blank');
        //await Process.run('xdg-open', [filePath]);
      } else {
        print('Opening files is not supported on this platform.');
      }
    } else {
      print('File not found: $filePath');
    }
  }
}
