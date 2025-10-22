import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/models/test_report_data_model.dart';
import 'package:lis_desktop_app/screens/pdf_report/pdf_action.dart';
import 'package:lis_desktop_app/screens/pdf_report/pdf_data.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TestReportScreen extends StatefulWidget {
  const TestReportScreen({super.key});

  @override
  State<TestReportScreen> createState() => _TestReportScreenState();
}

class _TestReportScreenState extends State<TestReportScreen> {
  late TestReportDataModel testReportDataModel;
  final pdf = pw.Document();

  @override
  void initState() {
    super.initState();
    testReportDataModel = getTestReportData();
  }

  TestReportDataModel getTestReportData() {
    TestReportDataModel testReportDataModel = TestReportDataModel(
        statusCode: 1,
        message: "Report text from Model",
        doctorName: "Dr.Meenu",
        doctorSignature: "assets/signature.png",
        userName: "Shahban Ali",
        age: "35",
        gender: "Male",
        orderId: " 230502155411M1",
        himsId: "165434",
        sample: "",
        collectedOn: 1684929199000,
        receivedOn: 1684929199000,
        reportedOn: 1684929199000,
        refBy: "Dr.Meenu",
        imgHeader: "assets/img_header.png",
        imgFooter: "assets/img_footer.png",
        testResults: getTestResultList(),
        doctorProfile: doctorProfile());

    return testReportDataModel;
  }

  List<TestResults> getTestResultList() {
    List<TestResults> testResultList = [];
    TestResults testResults = TestResults(
        profileName: "CBC",
        investigationTitle:
            "Himoglobin(HB) this is a long long name of the investigation",
        investigationSubTitle: "Spectrophotometry(EDTA blood)",
        observedValue: 13.0,
        unit: "mg/dL",
        biologicalRefMin: 12.0,
        biologicalRefMax: 15.6,
        resultFlag: 2);

    for (int i = 0; i < 50; i++) {
      testResultList.add(testResults);
    }

    return testResultList;
  }

  List<DoctorProfile> doctorProfile() {
    List<DoctorProfile> doctorProfileList = [];
    DoctorProfile doctorProfile = DoctorProfile(
      doctorName: "Dr.Meenu",
      doctorSignature: "assets/signature.png",
    );
    for (int i = 0; i < 3; i++) {
      doctorProfileList.add(doctorProfile);
    }
    return doctorProfileList;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Container(
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white30),
            color: const Color.fromARGB(128, 33, 47, 60),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: buildReportScreen(),
          )),
    );
  }

  Widget buildReportScreen() {
    String pdfName = "testpdf";

    return Expanded(
      child: PdfPreview(
        build: (format) =>
            PDFActions(pdfName, "$pdfName.pdf", generatePdfReport)
                .builder(format, testReportDataModel),
        //allowPrinting: true,
        //allowSharing: true,
        useActions: true,
        pdfFileName: "$pdfName.pdf",
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        previewPageMargin: const EdgeInsets.symmetric(horizontal: 300),
        loadingWidget: const Text('Loading Report, Please wait...'),
      ),
    );
  }
}
