import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/models/internal_remark_audit_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/results_utility.dart';
import 'package:pluto_grid/pluto_grid.dart';

class InternalRemarkViewAuditScreen extends StatefulWidget {
  final String? testBookingId;
  const InternalRemarkViewAuditScreen({super.key, required this.testBookingId});

  @override
  State<InternalRemarkViewAuditScreen> createState() =>
      _InternalRemarkViewAuditScreenState();
}

class _InternalRemarkViewAuditScreenState
    extends State<InternalRemarkViewAuditScreen> {
  InternalRemarkAuditModel? resultAuditModel;
  late final PlutoGridStateManager stateManager;
  final List<PlutoRow> rows = [];
  String testId = "";
  final ScrollController remarkScrollController = ScrollController();

  @override
  initState() {
    super.initState();

    if (widget.testBookingId != null) {
      testId = widget.testBookingId!;
    }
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
                      future: APIManager().getInternalRemarkAudit(testId),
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
                          resultAuditModel = data;
                          return auditReportlistView(
                              data!.importantRemarkAuditList!);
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
    return Row(
      children: [
        const Text(
          "Audit Report",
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

  Widget auditReportlistView(List<ImportantRemarkAuditList> resultAuditList) {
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

  Widget getAuditCard(ImportantRemarkAuditList resultAuditModel) {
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
              const Text("Remark: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                ResultsUtility.fixNullString(
                    resultAuditModel.importantRemarkText),
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Save Name: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Flexible(
                child: Text(
                  "${resultAuditModel.saveFirstName.toString()} ${resultAuditModel.saveLastName!}",
                  style: const TextStyle(color: LisColor.colorWhite),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2, // Handling overflow
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Save Date: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                resultAuditModel.saveDate == null ||
                        resultAuditModel.saveDate == 0
                    ? '' // If deleteDate is null or empty, display an empty string
                    : Commonfunctions.instance.getFormatedDateFromTimestamp(
                        resultAuditModel.saveDate!),
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Delete Name: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                "${resultAuditModel.deleteFirstName.toString()} ${resultAuditModel.deleteFirstName.toString()}",
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text("Delete Date: ",
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                // Commonfunctions.instance
                //     .getFormatedDateFromTimestamp(resultAuditModel.deleteDate!),
                // style: const TextStyle(color: LisColor.colorWhite),

                resultAuditModel.deleteDate == null ||
                        resultAuditModel.deleteDate == 0
                    ? '' // If deleteDate is null or empty, display an empty string
                    : Commonfunctions.instance.getFormatedDateFromTimestamp(
                        resultAuditModel.deleteDate!),
                style: const TextStyle(color: LisColor.colorWhite),
              ),
            ],
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}
