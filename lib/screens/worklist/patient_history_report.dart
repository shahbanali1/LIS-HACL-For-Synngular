import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/patient_history_result_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';

class PatientHistoryReportScreen extends StatefulWidget {
  final Patient? patient;
  const PatientHistoryReportScreen({super.key, required this.patient});

  @override
  State<PatientHistoryReportScreen> createState() =>
      _PatientHistoryReportScreenState();
}

class _PatientHistoryReportScreenState
    extends State<PatientHistoryReportScreen> {
  PatientHistoryResultModel? resultModel;
  final ScrollController resultScrollController = ScrollController();

  @override
  initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                closeWidget(),
                const Divider(
                  color: Colors.white12,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height - 210,
                  child: FutureBuilder(
                      future: APIManager().getPatientHistoryResultAPI(
                          widget.patient!.bookingId!),
                      builder: ((context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                LisColor.secondaryColor),
                          ));
                        } else if (snapshot.hasError) {
                          return Center(
                              child:
                                  Text('Report not found: ${snapshot.error}'));
                        } else {
                          final data = snapshot.data;
                          resultModel = data;
                          return reportlistView(data!.resultTestList!);
                        }
                      })),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget closeWidget() {
    return Column(
      children: [
        Row(
          children: [
            Text(
              "Patient Name: ${widget.patient!.firstName} ${widget.patient!.lastName}",
              style: const TextStyle(color: LisColor.colorWhite),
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
        ),
        const SizedBox(
          height: 5,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text("Gender: ",
                style: TextStyle(color: Colors.white70, fontSize: 11)),
            Text(
              "${widget.patient!.gender}",
              style: const TextStyle(color: LisColor.colorWhite),
            ),
          ],
        ),
        const SizedBox(
          height: 5,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text("Age: ",
                style: TextStyle(color: Colors.white70, fontSize: 11)),
            Text(
              Commonfunctions.instance.getAgeRelative(widget.patient!.dob),
              style: const TextStyle(color: LisColor.colorWhite),
            ),
          ],
        ),
      ],
    );
  }

  Widget reportlistView(List<ResultTestList> resultList) {
    return Scrollbar(
      controller: resultScrollController,
      child: resultList.isEmpty
          ? const Center(
              child: Text(
                'Result not found',
                style: TextStyle(color: Colors.white),
              ), // Your empty list message
            )
          : Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text("Test Name",
                        style: TextStyle(color: LisColor.colorWhite)),
                    Spacer(),
                    Text(
                      "Result Value",
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                  ],
                ),
                const Divider(
                  color: Colors.white12,
                ),
                Expanded(
                  child: ListView.builder(
                      shrinkWrap: true,
                      controller: resultScrollController,
                      itemCount: resultList.length,
                      itemBuilder: (context, index) {
                        return getResultCard(resultList[index]);
                      }),
                ),
              ],
            ),
    );
  }

  Widget getResultCard(ResultTestList resultTestList) {
    return Container(
      //color: LisColor.backgroundColorLight,
      padding: const EdgeInsets.all(
        8,
      ),
      decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          color: LisColor.backgroundColorLight),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        //crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${ResultsUtility.fixNullString(resultTestList.testName)}: ",
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
              const Spacer(),
              Flexible(
                child: Text(
                  ResultsUtility.fixNullString(resultTestList.value),
                  style: const TextStyle(color: LisColor.colorWhite),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
