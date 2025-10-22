import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/models/histo_cyto_audit_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:pluto_grid/pluto_grid.dart';

class HistoCytoAuditReportScreen extends StatefulWidget {
  final String? testId;
  final String testName;
  const HistoCytoAuditReportScreen(
      {super.key, required this.testId, required this.testName});

  @override
  State<HistoCytoAuditReportScreen> createState() =>
      _HistoCytoAuditReportScreenState();
}

class _HistoCytoAuditReportScreenState
    extends State<HistoCytoAuditReportScreen> {
  HistoCytoAuditModel? resultAuditModel;
  late final PlutoGridStateManager stateManager;
  final List<PlutoRow> rows = [];
  String testId = "";
  final ScrollController remarkScrollController = ScrollController();

  @override
  initState() {
    super.initState();

    if (widget.testId != null) {
      testId = widget.testId!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Center(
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
                    future: APIManager().histoCytoAuditReport(testId),
                    builder: ((context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              LisColor.secondaryColor),
                        ));
                      } else if (snapshot.hasError) {
                        return Center(
                            child: Text('Report not found: ${snapshot.error}'));
                      } else {
                        final data = snapshot.data;
                        resultAuditModel = data;
                        return auditReportlistView(
                            data!.lisOptionalTestResultAuditDataList!);
                      }
                    })),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget closeWidget() {
    return Row(
      children: [
        SizedBox(
          width: 450,
          child: Text(
            "Test Name: ${widget.testName} Audit Report.",
            style: const TextStyle(color: LisColor.colorWhite),
          ),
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

  Widget auditReportlistView(
      List<LisOptionalTestResultAuditDataList> resultAuditList) {
    return Scrollbar(
      controller: remarkScrollController,
      child: resultAuditList.isEmpty
          ? const Center(
              child: Text(
                'Audit report not found',
                style: TextStyle(color: Colors.white),
              ), // Your empty list message
            )
          : ListView.builder(
              shrinkWrap: true,
              controller: remarkScrollController,
              itemCount: resultAuditList.length,
              itemBuilder: (context, index) {
                return getAuditCard(resultAuditList[index]);
              }),
    );
  }

  Widget getAuditCard(LisOptionalTestResultAuditDataList resultAuditModel) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Date Time: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                Commonfunctions.instance
                    .getFormatedDateFromTimestamp(resultAuditModel.savedAt!),
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Updated By: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                ResultsUtility.fixNullString(resultAuditModel.fullName),
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Biopsy Number: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                resultAuditModel.biopsyNo!,
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Number Of Blocks: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                ResultsUtility.fixNullString(
                    resultAuditModel.noOfBlock.toString()),
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Number Of Slides: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                ResultsUtility.fixNullString(
                    resultAuditModel.noOfSlides.toString()),
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.start,
          //   children: [
          //     const Text("Updated By: ",
          //         style: TextStyle(color: Colors.white70, fontSize: 11)),
          //     Flexible(
          //       child: Text(
          //         resultAuditModel.biopsyNo!,
          //         style: const TextStyle(color: LisColor.colorWhite),
          //         overflow: TextOverflow.ellipsis,
          //         maxLines: 2, // Handling overflow
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}
