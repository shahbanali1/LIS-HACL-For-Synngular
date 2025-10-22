import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/screens/reports/critical_result_report_screen.dart';
import 'package:lis_desktop_app/screens/reports/patient_test_detail_admin.dart';
import 'package:lis_desktop_app/screens/reports/patient_test_details_doctor.dart';
import 'package:lis_desktop_app/screens/reports/rejected_test_report_screen.dart';
import 'package:lis_desktop_app/screens/reports/summary_report_screen.dart';
import 'package:lis_desktop_app/screens/reports/report_test_count_wise_screen.dart';
import 'package:lis_desktop_app/screens/reports/test_wise_report_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';

class ReportTypeScreen extends StatefulWidget {
  const ReportTypeScreen({super.key});

  @override
  State<ReportTypeScreen> createState() => _ReportTypeScreenState();
}

class _ReportTypeScreenState extends State<ReportTypeScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18.0, bottom: 18, right: 18),
      child: Container(
          height: UIHelper.getInnerScreenHeight(context),
          decoration: const BoxDecoration(
            color: Color.fromARGB(128, 33, 47, 60),
            borderRadius: BorderRadius.all(
              Radius.circular(32),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: buildScreen(),
          )),
    );
  }

  Widget buildScreen() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _getResultTypeWidget("Summary Report"),
        if (SharedPreferenceData().getRoleCode() == LisConstants.admin)
          _getResultTypeWidget("Test Count Report"),
        //_testCountReportWidget(),
        //_testWiseReportWidget()
        _getResultTypeWidget("Test Wise Report"),
        _getResultTypeWidget("Rejected Test Report"),
        _getResultTypeWidget("Patient Test Details"),
        //Critical value report hided as per prashant sir on  18 August 2025
        // _getResultTypeWidget("Critical Results")
      ],
    );
  }

  Widget _getResultTypeWidget(String type) {
    return Ink(
      width: 275,
      height: 125,
      decoration: const BoxDecoration(
        color: Color.fromARGB(128, 33, 47, 60),
        borderRadius: BorderRadius.all(
          Radius.circular(32),
        ),
      ),
      child: InkWell(
        borderRadius: const BorderRadius.all(
          Radius.circular(32),
        ),
        enableFeedback: false,
        onTap: () {
          if (type == "Summary Report") {
            showDialog(
                context: context,
                builder: (context) => const Dialog(
                      child: ReportScreen(),
                    )).then((value) {
              setState(() {});
            });
          } else if (type == "Test Count Report") {
            showDialog(
                context: context,
                builder: (context) => const Dialog(
                      child: ReportTestCountWiseScreen(),
                    )).then((value) {
              setState(() {});
            });
          } else if (type == "Test Wise Report") {
            showDialog(
                context: context,
                builder: (context) => const Dialog(
                      child: TestWiseReportScreen(),
                    )).then((value) {
              setState(() {});
            });
          } else if (type == "Rejected Test Report") {
            showDialog(
                context: context,
                builder: (context) => const Dialog(
                      child: RejectedTestReportScreen(),
                    )).then((value) {
              setState(() {});
            });
          } else if (type == "Patient Test Details") {
            showDialog(
                context: context,
                builder: (context) => Dialog(
                      child: SharedPreferenceData().getRoleCode() ==
                              LisConstants.admin
                          ? const PatientTestDetailsAdminScreen()
                          : const PatientTestDetailDoctorScreen(),
                    )).then((value) {
              setState(() {});
            });
          } else if (type == "Critical Results") {
            showDialog(
                context: context,
                builder: (context) => const Dialog(
                      child: CriticalResultReportScreen(),
                    )).then((value) {
              setState(() {});
            });
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              type,
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _testCountReportWidget() {
  //   return Ink(
  //     width: 275,
  //     height: 125,
  //     decoration: const BoxDecoration(
  //       color: Color.fromARGB(128, 33, 47, 60),
  //       borderRadius: BorderRadius.all(
  //         Radius.circular(32),
  //       ),
  //     ),
  //     child: InkWell(
  //       borderRadius: const BorderRadius.all(
  //         Radius.circular(32),
  //       ),
  //       enableFeedback: false,
  //       onTap: () {
  //         showDialog(
  //             context: context,
  //             builder: (context) => const Dialog(
  //                   child: ReportTestCountWiseScreen(),
  //                 )).then((value) {
  //           setState(() {});
  //         });
  //       },
  //       child: const Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         crossAxisAlignment: CrossAxisAlignment.center,
  //         children: [
  //           Text(
  //             "Test Count Report",
  //             style: TextStyle(fontSize: 18, color: Colors.white),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _testWiseReportWidget() {
  //   return Ink(
  //     width: 275,
  //     height: 125,
  //     decoration: const BoxDecoration(
  //       color: Color.fromARGB(128, 33, 47, 60),
  //       borderRadius: BorderRadius.all(
  //         Radius.circular(32),
  //       ),
  //     ),
  //     child: InkWell(
  //       borderRadius: const BorderRadius.all(
  //         Radius.circular(32),
  //       ),
  //       enableFeedback: false,
  //       onTap: () {
  //         showDialog(
  //             context: context,
  //             builder: (context) => const Dialog(
  //                   child: TestWiseReportScreen(),
  //                 )).then((value) {
  //           setState(() {});
  //         });
  //       },
  //       child: const Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         crossAxisAlignment: CrossAxisAlignment.center,
  //         children: [
  //           // Icon(
  //           //   Icons.add_box,
  //           //   color: Colors.white,
  //           //   size: 32,
  //           // ),
  //           // SizedBox(
  //           //   width: 20,
  //           // ),
  //           Text(
  //             "Test Wise Report",
  //             style: TextStyle(fontSize: 18, color: Colors.white),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
