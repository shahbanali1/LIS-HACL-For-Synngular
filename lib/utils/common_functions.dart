import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/screen_route_name.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/save_test_result_request.dart';
import 'package:lis_desktop_app/models/test_result.dart';
import 'package:lis_desktop_app/screens/login/login_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:markdown/markdown.dart' as md;

class Commonfunctions {
  Commonfunctions._privateConstructor();
  static final Commonfunctions instance = Commonfunctions._privateConstructor();

  showDialogOk(BuildContext context, String message,
      {Function? onOkClick, bool shouldPopOnClick = true}) {
    Widget continueButton = TextButton(
      child: const Text("OK"),
      onPressed: () {
        if (shouldPopOnClick) {
          Navigator.pop(context);
        }
        if (onOkClick != null) {
          onOkClick();
        }
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      //title: const Text("Title"),
      content: Text(message),
      actions: [
        continueButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () {
            return Future.value(false);
          },
          child: alert,
        );
      },
    );
  }

  showLoaderDialog(BuildContext context, String message) {
    AlertDialog alert = AlertDialog(
      content: Row(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(
            width: 10,
          ),
          Flexible(child: Text(message)),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  showSnackBar(BuildContext context, String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SnackBar snackBar = SnackBar(content: Text(message));

      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    });
  }

  getDecimalTextInputFormatter() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
      TextInputFormatter.withFunction((oldValue, newValue) {
        try {
          final text = newValue.text;
          if (text.isNotEmpty) double.parse(text);
          return newValue;
        } catch (e) {}
        return oldValue;
      }),
    ];
  }

  bool shouldShowExportButton(int fromDateMillis) {
    final fromDate = DateTime.fromMillisecondsSinceEpoch(fromDateMillis);
    final now = DateTime.now();

    // Calculate the date 3 months ago from now
    final threeMonthsAgo = DateTime(now.year, now.month - 3, now.day);

    // Return true if fromDate is within 3 months, false otherwise
    return fromDate.isAfter(threeMonthsAgo);
  }

  //  getDecimalTextInputFormatter() {
  //   return [
  //     //FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
  //     FilteringTextInputFormatter.allow(RegExp(r'^-?[0-9.]*$')),
  //     TextInputFormatter.withFunction((oldValue, newValue) {
  //       try {
  //         final text = newValue.text;
  //         if (text.isNotEmpty) toString();
  //         return newValue;
  //       } catch (e) {}
  //       return oldValue;
  //     }),
  //   ];
  // }

  TextInputFormatter getDecimalAndMinusTextInputFormatter() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      if (newValue.text.isEmpty) {
        return newValue;
      }

      final validCharacters = RegExp(r'^-?\d*\.?\d*$');
      if (!validCharacters.hasMatch(newValue.text)) {
        return oldValue;
      }

      return newValue;
    });
  }

  DateTime getDateTimeFromTimestamp(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  confirmationDialogYesNo(BuildContext context, String message,
      Function? onYesClick, Function? onNoClick) {
    // set up the buttons
    Widget cancelButton = TextButton(
      child: const Text("No"),
      onPressed: () {
        if (onNoClick != null) {
          Navigator.pop(context);
          onNoClick();
        } else {
          Navigator.pop(context);
        }
      },
    );
    Widget continueButton = TextButton(
      child: const Text("Yes"),
      onPressed: () {
        if (onYesClick != null) {
          Navigator.pop(context);
          onYesClick();
        } else {
          Navigator.pop(context);
        }
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      //title: const Text("Title"),
      content: Text(message),
      actions: [
        cancelButton,
        continueButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  logoutUser(BuildContext context) {
    SharedPreferenceData().setUserToken("");
    SharedPreferenceData().setUserID("");
    SharedPreferenceData().setUserRole("");
    SharedPreferenceData().setUserGroup("");
    SharedPreferenceData().setUserGroupId("");
    SharedPreferenceData().setCenterId("");
    SharedPreferenceData().setRoleCode(0);
    SharedPreferenceData().setBookingFromDate(0);
    SharedPreferenceData().setBookingToDate(0);
    SharedPreferenceData().setDepartment("");
    SharedPreferenceData().setLoggedIn(false);

    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (BuildContext context) => const LoginScreen()),
        ModalRoute.withName(ScreenRouteName
            .loginScreenRoute) // Replace this with your root screen's route name (usually '/')
        );
  }

  String getFormatedDateFromTimestamp(int timestamp) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    DateFormat formatter = DateFormat('dd/MM/yyyy HH:mm:ss a');
    return formatter.format(dateTime);
  }

  String getFormatedDateFromTimestampDDMMYYYY(int timestamp) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(dateTime);
  }

  int fixBookingDate(int bookingDate) {
    String numberString = bookingDate.toString();
    int length = numberString.length;
    if (length == 10) {
      return bookingDate * 1000;
    }
    return bookingDate;
  }

  String markdownToHtml(String markdown) {
    const ls = LineSplitter();
    List<String> lines = ls.convert(markdown);
    int tableStartIndex = -1;
    int tableEndIndex = -1;

    for (int index = 0; index < lines.length; index++) {
      String currentLine = lines[index];

      if (currentLine.contains("|") && tableStartIndex == -1) {
        tableStartIndex = index;
      } else if (tableStartIndex > -1 &&
          (currentLine.isEmpty || index == lines.length - 1)) {
        tableEndIndex = index;
      }
    }

    if (tableStartIndex > -1 &&
        tableEndIndex > -1 &&
        tableEndIndex > tableStartIndex) {
      List<String> tableLines =
          lines.sublist(tableStartIndex, tableEndIndex + 1);
      String tableHtml = "<table>";
      var tableHead = tableLines.removeAt(0).split("|");
      String th = "<tr>";
      for (String c in tableHead) {
        th = "$th<th>$c</th>";
      }
      th = "$th</tr>";

      tableHtml = tableHtml + th;

      tableLines.removeAt(0);

      for (String tl in tableLines) {
        var rowData = tl.split("|");
        var row = "<tr>";
        for (String col in rowData) {
          row = "$row<td>$col</td>";
        }
        row = "$row</tr>";

        tableHtml = tableHtml + row;
      }
      tableHtml = "$tableHtml</table>";

      var markdownStart = lines.sublist(0, tableStartIndex).join("\n");
      var markdownEnd = lines.sublist(tableEndIndex + 1).join("\n");

      markdown = "$markdownStart\n$tableHtml\n$markdownEnd";
    }

    final html = md.markdownToHtml(markdown);

    return html;
  }

  String listToJson(List<List<String>> list) {
    return jsonEncode(list);
  }

  List<List<String>> jsonToList(String jsonString) {
    List<dynamic> jsonList = jsonDecode(jsonString);
    List<List<String>> list = [];
    for (var i = 0; i < jsonList.length; i++) {
      List<dynamic> innerList = jsonList[i];
      List<String> stringList = [];
      for (var j = 0; j < innerList.length; j++) {
        stringList.add(innerList[j].toString());
      }
      list.add(stringList);
    }
    return list;
  }

  String listToHtmlTable(List<List<String>> data) {
    final buffer = StringBuffer();
    buffer.write('<table border="1" class="tblCls">');
    for (final row in data) {
      buffer.write('<tr>');
      for (final cell in row) {
        buffer.write('<td class="tdCls">$cell</td>');
      }
      buffer.write('</tr>');
    }
    buffer.write('</table>');
    return buffer.toString();
  }

  List<int> getListBaudRate = [1200, 2400, 4800, 9600, 19200, 57600, 115200];

  List<int> getDataBitsList = [5, 6, 7, 8];

  List<String> getListCommunicationType = ['Uni-D', 'Bi-D'];
  List<String> getListParity = ['None', 'Even', 'Odd'];

  List<String> getListConnectionMode = ['Serial', 'Lan'];
  List<String> getListLanType = ['Server', 'Clint'];

  String removeMarkdown(String markdown) {
    // Replace bold text with plain text
    markdown = markdown.replaceAll(RegExp(r'\*\*(.+?)\*\*'), '');
    markdown = markdown.replaceAll(RegExp('__(.+?)__'), '');

    // Replace italicized text with plain text
    markdown = markdown.replaceAll(RegExp('_(.+?)_'), '');
    markdown = markdown.replaceAll(RegExp(r'\*(.+?)\*'), '');

    // Replace strikethrough text with plain text
    markdown = markdown.replaceAll(RegExp('~~(.+?)~~'), '');

    // Replace inline code blocks with plain text
    markdown = markdown.replaceAll(RegExp('`(.+?)`'), '');

    // Replace code blocks with plain text
    markdown =
        markdown.replaceAll(RegExp(r'```[\s\S]*?```', multiLine: true), '');
    markdown =
        markdown.replaceAll(RegExp(r'```[\s\S]*?```', multiLine: true), '');

    // Remove links
    markdown = markdown.replaceAll(RegExp(r'\[(.+?)\]\((.+?)\)'), '');

    // Remove images
    markdown = markdown.replaceAll(RegExp(r'!\[(.+?)\]\((.+?)\)'), '');

    // Remove headings
    markdown =
        markdown.replaceAll(RegExp(r'^#+\s+(.+?)\s*$', multiLine: true), '');
    markdown = markdown.replaceAll(RegExp(r'^\s*=+\s*$', multiLine: true), '');
    markdown = markdown.replaceAll(RegExp(r'^\s*-+\s*$', multiLine: true), '');

    // Remove blockquotes
    markdown =
        markdown.replaceAll(RegExp(r'^\s*>\s+(.+?)\s*$', multiLine: true), '');

    // Remove lists
    markdown = markdown.replaceAll(
      RegExp(r'^\s*[\*\+-]\s+(.+?)\s*$', multiLine: true),
      '',
    );
    markdown = markdown.replaceAll(
      RegExp(r'^\s*\d+\.\s+(.+?)\s*$', multiLine: true),
      '',
    );

    // Remove horizontal lines
    markdown =
        markdown.replaceAll(RegExp(r'^\s*[-*_]{3,}\s*$', multiLine: true), '');

    return markdown;
  }

  SaveTestResultRequest getSaveTestResultRequest(
      String bookingId, TestResult tr, String rejectionReason) {
    final SaveTestResultRequest request = SaveTestResultRequest();
    request.analyserId = tr.analyserId;
    request.analyserTestCode = tr.analyserTestCode;
    request.analyserTestName = tr.testName;
    request.barCode = tr.barCode;
    request.comments = tr.comments;
    request.commentsHtml = tr.commentHtml;
    request.commentsJson = tr.commentJson;
    request.crmTestCode = tr.crmTestId;
    request.displayReading = tr.displayReading;
    request.docsUrl = "";
    request.endTestDate = tr.endTestDate;
    request.profileCode = "";
    request.repeatedReason = "";
    if (tr.resultStatus == null) {
      request.resultFlag = 0;
    } else {
      request.resultFlag = convertStatusToInt(tr.resultStatus.toString());
    }

    request.resultRangeFrom = tr.resultRangeFrom;
    request.resultRangeTo = tr.resultRangeTo;
    request.resultType = tr.resultType;
    request.resultUnit = tr.resultUnit;
    request.resultValue = tr.resultValue;
    request.resultValueHtml = tr.resultValueHtml;
    request.resultValueJson = tr.resultValueJson;
    request.startTestDate = tr.startTestDate;
    request.centerId = SharedPreferenceData().getCenterID();
    request.technique = tr.technique;
    request.testBookingId = bookingId;
    request.testInfoId = tr.testInfoId;
    request.testName = tr.testName;
    request.testResultDate = DateTime.now().millisecondsSinceEpoch;
    request.resultId = tr.resultId;
    request.analyserValue = tr.analyserValue;
    request.analyserName = tr.analyserName;
    request.tableJson = tr.tableJson;
    request.rejectedSampleStatus = rejectionReason;

    return request;
  }

  String getAgeRelative(timestamp) {
    var birthDate = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    var currentDate = DateTime.now();

    int totalDays = currentDate.difference(birthDate).inDays;
    int years = totalDays ~/ 365;
    int months = (totalDays - years * 365) ~/ 30;
    int days = totalDays - years * 365 - months * 30;
    print("$years $months $days $totalDays");

    if (years > 0) {
      return "$years Years";
    } else if (months > 0) {
      return "$months Months";
    }
    return "$days Days";
  }

  // int convertStatusToInt(String status) {
  //   if (status.toLowerCase() == "normal") {
  //     return 0;
  //   } else if (status.toLowerCase() == "low") {
  //     return -1;
  //   } else {
  //     return 1;
  //   }
  // }

  int convertStatusToInt(String status) {
    if (status.toLowerCase() == "normal") {
      return 0;
    } else if (status.toLowerCase() == "low") {
      return -1;
    } else if (status.toLowerCase() == "critical low") {
      return -2;
    } else if (status.toLowerCase() == "critical high") {
      return 2;
    } else {
      return 1;
    }
  }

  List<String> getPatientTypeList = [
    "Authentication Pending",
    "Final Authenticated",
    "Provisional Authenticated"
  ];

  List<String> getRejectReasonList = [
    "Hemolysed sample",
    "Clot sample",
    "Lipemic Sample",
    "Quantity not sufficient",
    "Repeat Sample"
  ];

  List<String> getGenderList = ["Male", "Female", "Other"];

  Color getTableRowColorforDoctor(Patient patient) {
    Color rowColor = LisColor.backgroundColorDark;
    if (patient.importantRemark!) {
      rowColor = LisColor.colorImportantRemark;
    } else if (patient.authorizedResult! > 0 && patient.importantRemark!) {
      rowColor = LisColor.colorImportantRemark;
    } else if (patient.totalTest == patient.authorizedResult) {
      rowColor = LisColor.fullyAuthorized;
    } else if (patient.authorizedResult! > 0) {
      rowColor = LisColor.partiallyAuthorized;
    } else {
      rowColor = LisColor.backgroundColorDark;
    }
    return rowColor;
  }

  Color getTableRowColorforLT(Patient patient) {
    Color rowColor = LisColor.backgroundColorDark;
    if (patient.importantRemark!) {
      rowColor = LisColor.colorImportantRemark;
    } else if (patient.totalReportResult! > 0 && patient.importantRemark!) {
      rowColor = LisColor.colorImportantRemark;
    } else if (patient.totalTest == patient.totalReportResult) {
      rowColor = LisColor.fullyAuthorized;
    } else if (patient.totalReportResult! > 0) {
      rowColor = LisColor.partiallyAuthorized;
    } else {
      rowColor = LisColor.backgroundColorDark;
    }
    return rowColor;
  }
}

class NumberRangeInputFormatter extends TextInputFormatter {
  final int min;
  final int max;

  NumberRangeInputFormatter({required this.min, required this.max});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final int? value = int.tryParse(newValue.text);

    if (value == null || value < min || value > max) {
      return oldValue;
    }

    return newValue;
  }
}

showOkDialog(BuildContext context, String message) {
  Widget okButton = TextButton(
    child: const Text("OK"),
    onPressed: () {
      Navigator.of(context).pop();
    },
  );

  AlertDialog alert = AlertDialog(
    title: const Text("Add Machine"),
    content: Text(message),
    actions: [
      okButton,
    ],
  );

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );
}
