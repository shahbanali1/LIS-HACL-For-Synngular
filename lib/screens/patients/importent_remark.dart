import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/important_remark_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/reports/internal_remark_view_audit.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class ImportentRemarkScreen extends StatefulWidget {
  final String? bookingTestId;
  final bool showReply;
  const ImportentRemarkScreen(
      {super.key, this.bookingTestId, this.showReply = true});

  @override
  State<ImportentRemarkScreen> createState() => _ImportentRemarkScreenState();
}

class _ImportentRemarkScreenState extends State<ImportentRemarkScreen> {
  final ScrollController remarkScrollController = ScrollController();
  TextEditingController remarkController = TextEditingController();
  late Future<ImportantRemarkModel> importantRemarkList;

  @override
  void initState() {
    super.initState();
  }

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
                remarkCloseWidget(),
                const Divider(
                  color: Colors.white12,
                ),
                const SizedBox(height: 10),
                FutureBuilder<ImportantRemarkModel>(
                    future: APIManager()
                        .getImportantRemark(widget.bookingTestId.toString()),
                    builder: (BuildContext context,
                        AsyncSnapshot<ImportantRemarkModel> snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return SizedBox(
                            height: MediaQuery.of(context).size.height - 314,
                            child: const Center(
                                child: CircularProgressIndicator(
                              color: LisColor.infoColor,
                            )));
                      } else {
                        if (snapshot.hasError) {
                          return SizedBox(
                            height: MediaQuery.of(context).size.height - 314,
                            child: const Text(
                              "Unable to load remarks. Please try again later",
                              style: TextStyle(color: LisColor.errorColor),
                            ),
                          );
                        } else {
                          if (snapshot.data!.importantRemark!.isEmpty) {
                            return SizedBox(
                              height: MediaQuery.of(context).size.height - 314,
                              child: const Center(
                                child: Text(
                                  "No remarks found",
                                  style: TextStyle(color: LisColor.errorColor),
                                ),
                              ),
                            );
                          }
                          return SizedBox(
                            height: MediaQuery.of(context).size.height - 314,
                            child:
                                remarklistView(snapshot.data!.importantRemark!),
                          );
                        }
                      }
                    }),
                const Divider(
                  color: Colors.white12,
                ),
                Visibility(
                  visible: widget.showReply,
                  child: writeRemarkWidget(),
                ),
                Visibility(
                  visible: !widget.showReply,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyleGreen,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      "Close",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget remarkCloseWidget() {
    return Row(
      children: [
        const Text(
          "Remarks",
          style: TextStyle(color: LisColor.colorWhite),
        ),
        const Spacer(),
        ElevatedButton(
          style: LisStyles.submitButtonStyle,
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => FractionallySizedBox(
                  widthFactor: .4,
                  child: Dialog(
                    child: InternalRemarkViewAuditScreen(
                        testBookingId: widget.bookingTestId),
                  )),
            ).then((value) => setState(() {}));
          },
          child: const Text(
            "View Audit",
            style: TextStyle(fontSize: 11),
          ),
        ),
        const SizedBox(width: 10),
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

  Widget remarklistView(List<ImportantRemark> remarkList) {
    return Scrollbar(
      controller: remarkScrollController,
      child: ListView.builder(
          shrinkWrap: true,
          controller: remarkScrollController,
          itemCount: remarkList.length,
          itemBuilder: (context, index) {
            return getRemarkItems(remarkList[index]);
          }),
    );
  }

  Widget getRemarkItems(ImportantRemark importantRemark) {
    return Container(
      color: LisColor.backgroundColorLight,
      padding: const EdgeInsets.all(
        8,
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  "${importantRemark.saveFirstName.toString()} ${importantRemark.saveLastName.toString()}, ${Commonfunctions.instance.getFormatedDateFromTimestamp(importantRemark.saveDate!)}",
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
              IconButton(
                  onPressed: () {
                    removeRemark(importantRemark.importantRemarkId!);
                  },
                  icon: const Icon(
                    Icons.delete,
                    color: LisColor.colorRed,
                    size: 18,
                  ))
            ],
          ),
          const SizedBox(height: 5),
          Text(
            importantRemark.importantRemarkText.toString(),
            style: const TextStyle(color: LisColor.colorWhite),
          ),
        ],
      ),
    );
  }

  void removeRemark(String remarkId) {
    Commonfunctions.instance
        .confirmationDialogYesNo(context, "Are you sure to remove remark?", () {
      APIManager().removeImportantRemark(remarkId).then((value) {
        if (value.statusCode == 1) {
        } else {
          Commonfunctions.instance.showDialogOk(
              context, "Unable to remove remark. Please try again later");
        }
        setState(() {});
      });
    }, null);
  }

  Widget writeRemarkWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          cursorColor: Colors.white,
          style: const TextStyle(color: Colors.white),
          controller: remarkController,
          decoration: const InputDecoration(
            hintText: "Write your remark",
            hintStyle: TextStyle(color: Colors.white30),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(10),
              ),
            ),
            filled: true,
            fillColor: Colors.white10,
            isDense: true,
            contentPadding: EdgeInsets.all(15),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton(
            style: LisStyles.submitButtonStyle,
            onPressed: () {
              APIManager()
                  .addImportantRemark(widget.bookingTestId.toString(),
                      remarkController.text.trim().toString())
                  .then((value) {
                if (value.statusCode == 1) {
                  remarkController.text = "";
                } else {
                  Commonfunctions.instance.showDialogOk(
                      context, "Unable to add remark. Please try again later");
                }
                setState(() {});
              });
            },
            child: const Text(
              "Save",
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}
