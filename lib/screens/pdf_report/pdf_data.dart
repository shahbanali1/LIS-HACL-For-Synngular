import 'package:flutter/foundation.dart';
import 'package:lis_desktop_app/models/test_report_data_model.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<Uint8List> generatePdfReport(
    PdfPageFormat pageFormat, TestReportDataModel testReportDataModel) async {
  pw.Widget header = await _buildHeader(testReportDataModel);
  //pw.Widget footer = await _buildFooter(testReportDataModel);

  return await buildPdf(pageFormat, testReportDataModel, header);
}

Future<Uint8List> buildPdf(
  PdfPageFormat pageFormat,
  TestReportDataModel testReportDataModel,
  pw.Widget header,
) async {
  final pdfDoc = pw.Document();

  pdfDoc.addPage(
    pw.MultiPage(
        margin: pw.EdgeInsets.zero,
        header: (context) => header,
        footer: (context) => _buildFooter(context, testReportDataModel),
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
              //pw.Text("Full Body Checkup"),
              pw.Padding(
                padding:
                    const pw.EdgeInsets.only(left: 16, right: 16, bottom: 10),
                child: getTableHeaderWidget(testReportDataModel),
              ),
              //footer,

              pw.Padding(
                padding: const pw.EdgeInsets.only(
                  left: 30,
                  right: 30,
                  top: 10,
                ),
                child: pw.Text(
                  testReportDataModel.message.toString(),
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ]),
  );

  return pdfDoc.save();
}

// ignore: prefer_typing_uninitialized_variables
var footerImage;
// ignore: prefer_typing_uninitialized_variables
var imgQrCode;
// ignore: prefer_typing_uninitialized_variables
var doctorSignature;

// Widget html = Html(
//   data: """<div>
//         <h1>Demo Page</h1>
//         <p>This is a fantastic product that you should buy!</p>
//         <h3>Features</h3>
//         <ul>
//           <li>It actually works</li>
//           <li>It exists</li>
//           <li>It doesn't cost much!</li>
//         </ul>
//         <!--You can pretty much put any html in here!-->
//       </div>""",
// );

// Html getTextFromHTML() {
//   const htmlData = r"""<html><body><p>Hello!</p></body></html>""";
//   return Html(
//     data: htmlData,
//   );
// }

pw.Widget getTableHeaderWidget(TestReportDataModel model) {
  List<ReportHeaderDetails> resultList = buildHeaderItems(model);

  if (resultList.isEmpty) {
    return pw.Container(width: 0, height: 0);
  }

  const tableHeaders = [
    "Investigation",
    'Observed Value',
    'Unit',
    'Biological Ref Interval',
  ];

  return pw.Table.fromTextArray(
    headerAlignment: pw.Alignment.centerRight,
    headerDecoration: pw.BoxDecoration(
      border:
          pw.Border.all(width: 1, color: const PdfColor.fromInt(0xFF000000)),
    ),
    border: const pw.TableBorder(),
    headerHeight: 20,
    cellHeight: 20,
    cellAlignments: {
      0: pw.Alignment.centerLeft,
      1: pw.Alignment.centerLeft,
      2: pw.Alignment.centerLeft,
      3: pw.Alignment.centerLeft,
    },
    headerStyle: pw.TextStyle(
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
    ),
    // cellFormat: (index, data) {
    //   if (index == 0) {
    //     pw.Text(data.toString(),
    //         style: pw.TextStyle(fontWeight: pw.FontWeight.bold));
    //   }
    //   return "";
    // },
    cellFormat: (index, data) {
      if (index == 1) {
        pw.Text("data.toString()");
      }
      return data;
    },

    cellDecoration: (index, data, rowNum) {
      return const pw.BoxDecoration(
          // border: pw.Border(
          //   bottom: pw.BorderSide(
          //     color: PdfColor.fromInt(0xFF123122),
          //     width: .5,
          //   ),
          // ),
          //color: PdfColor.fromInt(0x00D5D5D5),
          );
    },
    cellStyle: pw.TextStyle(
      fontSize: 8,
      fontWeight: pw.FontWeight.bold,
      color: const PdfColor.fromInt(0xFF808080),
    ),

    rowDecoration: const pw.BoxDecoration(
        // border: pw.Border(
        //   bottom: pw.BorderSide(
        //     color: PdfColor.fromInt(0x00D5D5D5),
        //     width: .5,
        //   ),
        // ),
        ),
    headers: List<String>.generate(
      tableHeaders.length,
      (col) => tableHeaders[col],
    ),
    data: List<List<String>>.generate(
      resultList.length,
      (row) => List<String>.generate(
        tableHeaders.length,
        (col) => resultList[row].getIndex(col),
      ),
    ),
  );
}

List<ReportHeaderDetails> buildHeaderItems(TestReportDataModel model) {
  List<ReportHeaderDetails> medsList = [];

  if (model.testResults != null && model.testResults!.isNotEmpty) {
    for (var element in model.testResults!) {
      if (element.investigationTitle != null &&
          element.investigationTitle!.isNotEmpty &&
          element.investigationTitle!.toLowerCase() != "na") {
        ReportHeaderDetails reportAsHeader = ReportHeaderDetails();
        reportAsHeader.investigation =
            "${element.investigationTitle.toString()}\n${element.investigationSubTitle.toString()}";
        reportAsHeader.observedValue = element.observedValue.toString();
        reportAsHeader.unit = element.unit.toString();
        reportAsHeader.biologicalRefInterval =
            "${element.biologicalRefMin} - ${element.biologicalRefMax}";
        reportAsHeader.profileName = element.profileName.toString();
        medsList.add(reportAsHeader);
      }
    }
  }

  return medsList;
}

class ReportHeaderDetails {
  String investigation = "";
  String observedValue = "";
  String unit = "";
  String biologicalRefInterval = "";
  String profileName = "";

  String getIndex(
    int index,
  ) {
    switch (index) {
      case 0:
        return investigation;
      case 1:
        return observedValue;
      case 2:
        return unit;
      case 3:
        return biologicalRefInterval;
    }
    return '';
  }
}

Future<pw.Widget> _buildHeader(TestReportDataModel testReportDataModel) async {
  // final netImage =
  //     await networkImage(r'https://cdn.cdn.hindustanlab.com/$/yRpJ6');

  // return pw.Image(netImage);

  // var image = pw.MemoryImage(
  //   (await rootBundle.load('assets/hw_header_new.png')).buffer.asUint8List(),
  // );
  // return pw.Image(image);

  final assetsImage = await imageFromAssetBundle('assets/img_header.png');
  final assetsBarcode = await imageFromAssetBundle('assets/barcode.png');

  footerImage = await imageFromAssetBundle('assets/img_footer.png');
  imgQrCode = await networkImage(
      r'https://cdn.britannica.com/17/155017-050-9AC96FC8/Example-QR-code.jpg');
  doctorSignature = await imageFromAssetBundle(
      testReportDataModel.doctorSignature.toString());

  //return pw.Image(assetsImage);
  return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: pw.Column(children: [
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.SizedBox(height: 80, width: 200, child: pw.Image(assetsImage)),
          pw.SizedBox(height: 70, width: 100, child: pw.Image(assetsBarcode)),
        ]),
        _contentHeader(testReportDataModel),
      ]));
}

pw.Widget _buildFooter(pw.Context context, TestReportDataModel model) {
  // return pw.Image(netImage);
  return pw.Column(
    children: [
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 16),
        child:
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          for (int i = 0; i < model.doctorProfile!.length; i++)
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Image(doctorSignature, height: 75, width: 100),
                pw.Text(model.doctorName!,
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    )),
              ],
            ),
        ]),
      ),
      pw.SizedBox(height: 5),
      pw.Text('Page: ${context.pageNumber}/${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8)),
      //pw.Text('Page'),
      pw.SizedBox(height: 5),
      pw.Stack(children: [
        pw.Image(footerImage),
        pw.Align(
          alignment: pw.Alignment.bottomRight,
          child: pw.Padding(
              padding: const pw.EdgeInsets.only(right: 16),
              child: pw.Image(imgQrCode, height: 50, width: 50)),
        ),
      ])
    ],
  );
}

pw.Widget _contentHeader(TestReportDataModel model) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      pw.Container(
        width: double.infinity,
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(0),
          border: pw.Border.all(
              width: 1, color: const PdfColor.fromInt(0xFF000000)),
          color: const PdfColor.fromInt(0x00FFFFFF),
        ),
        child: pw.Padding(
          padding: const pw.EdgeInsets.all(12.0),
          child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                          flex: 6,
                          child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              mainAxisAlignment: pw.MainAxisAlignment.start,
                              children: [
                                pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.start,
                                    children: [
                                      pw.Expanded(
                                        flex: 2,
                                        child: pw.Column(
                                            crossAxisAlignment:
                                                pw.CrossAxisAlignment.start,
                                            children: [
                                              pw.Text('Order ID',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                              pw.SizedBox(height: 2),
                                              pw.Text('HIMS ID',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                              pw.SizedBox(height: 2),
                                              pw.Text('Name',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                              pw.SizedBox(height: 2),
                                              pw.Text('Gender/Age',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                            ]),
                                      ),
                                      pw.Expanded(
                                        flex: 8,
                                        child: pw.Column(
                                            crossAxisAlignment:
                                                pw.CrossAxisAlignment.start,
                                            children: [
                                              pw.Text(': ${model.orderId}',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                              pw.SizedBox(height: 2),
                                              pw.Text(': ${model.himsId}',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                              pw.SizedBox(height: 2),
                                              pw.Text(': ${model.userName}',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                              pw.SizedBox(height: 2),
                                              pw.Text(
                                                  ': ${model.gender} / ${model.age} yrs',
                                                  textAlign: pw.TextAlign.left,
                                                  style: const pw.TextStyle(
                                                      fontSize: 10)),
                                            ]),
                                      ),
                                    ]),
                              ])),
                      pw.Expanded(
                        flex: 4,
                        child: pw.Column(
                            mainAxisAlignment: pw.MainAxisAlignment.start,
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Row(
                                  mainAxisAlignment: pw.MainAxisAlignment.start,
                                  children: [
                                    pw.Expanded(
                                      flex: 3,
                                      child: pw.Column(
                                          crossAxisAlignment:
                                              pw.CrossAxisAlignment.start,
                                          children: [
                                            pw.Text('Collected On',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                            pw.SizedBox(height: 2),
                                            pw.Text('Received On',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                            pw.SizedBox(height: 2),
                                            pw.Text('Reported On',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                            pw.SizedBox(height: 2),
                                            pw.Text('Ref. By',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                          ]),
                                    ),
                                    pw.Expanded(
                                      flex: 7,
                                      child: pw.Column(
                                          crossAxisAlignment:
                                              pw.CrossAxisAlignment.start,
                                          children: [
                                            pw.Text(
                                                ': ${Commonfunctions.instance.getFormatedDateFromTimestamp(model.collectedOn!)}',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                            pw.SizedBox(height: 2),
                                            pw.Text(
                                                ': ${Commonfunctions.instance.getFormatedDateFromTimestamp(model.receivedOn!)}',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                            pw.SizedBox(height: 2),
                                            pw.Text(
                                                ': ${Commonfunctions.instance.getFormatedDateFromTimestamp(model.reportedOn!)}',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                            pw.SizedBox(height: 2),
                                            pw.Text(': ${model.refBy}',
                                                textAlign: pw.TextAlign.left,
                                                style: const pw.TextStyle(
                                                    fontSize: 10)),
                                          ]),
                                    ),
                                  ]),
                            ]),
                      ),
                    ]),
                pw.SizedBox(height: 2),
                pw.Row(children: [
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text('Sample',
                        style: const pw.TextStyle(fontSize: 10)),
                  ),
                  pw.Expanded(
                    flex: 9,
                    child: pw.Text('    : ${model.sample}',
                        style: const pw.TextStyle(fontSize: 10), maxLines: 1),
                  ),
                ]),
              ]),
        ),
      ),
    ],
  );
}
