import 'dart:async';
import 'dart:typed_data';
import 'package:lis_desktop_app/models/test_report_data_model.dart';
import 'package:pdf/pdf.dart';

typedef LayoutCallbackWithData = Future<Uint8List> Function(
    PdfPageFormat pageFormat, TestReportDataModel data);

class PDFActions {
  const PDFActions(this.name, this.fileName, this.builder,
      [this.needsData = false]);

  final String name;

  final String fileName;

  final LayoutCallbackWithData builder;

  final bool needsData;
}
