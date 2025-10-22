import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/models/cyto_histo_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/result/cyto_histo_audit_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class CytoHistoDetailScreen extends StatefulWidget {
  final TestAndResult testAndResult;
  const CytoHistoDetailScreen({
    super.key,
    required this.testAndResult,
  });

  @override
  State<CytoHistoDetailScreen> createState() => _CytoHistoDetailScreenState();
}

class _CytoHistoDetailScreenState extends State<CytoHistoDetailScreen> {
  final TextEditingController _biopsyController = TextEditingController();
  final TextEditingController _noOfSlideController = TextEditingController();
  final TextEditingController _noOfBlockController = TextEditingController();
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
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              popupCloseWidget(),
              const Divider(
                color: Colors.white12,
              ),
              const SizedBox(height: 10),
              FutureBuilder(
                future: APIManager().getCytoHistoDetailsAPI(
                    widget.testAndResult.test!.lisBookingInfoId
                        .toString()
                        .trim(),
                    widget.testAndResult.test!.lisTestInformationId
                        .toString()
                        .trim(),
                    "",
                    0,
                    0),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return getCytoHistoView(snapshot.data!);
                  } else if (snapshot.hasError) {
                    return getCytoHistoView(CytoHistoModel());
                  } else {
                    return const Center(
                      child: SizedBox(
                        width: 62,
                        height: 62,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 40),
              buttonContainerView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget getCytoHistoView(CytoHistoModel cytoHistoModel) {
    // Check and set Biopsy Number
    if (cytoHistoModel.lisOptionalTestResult?.biopsyNo != null &&
        cytoHistoModel.lisOptionalTestResult!.biopsyNo!.trim().isNotEmpty) {
      _biopsyController.text =
          cytoHistoModel.lisOptionalTestResult!.biopsyNo!.trim();
    }

    // Check and set Number of Blocks
    if (cytoHistoModel.lisOptionalTestResult?.noOfBlock != null) {
      _noOfBlockController.text =
          cytoHistoModel.lisOptionalTestResult!.noOfBlock.toString();
    }

    // Check and set Number of Slides
    if (cytoHistoModel.lisOptionalTestResult?.noOfSalid != null) {
      _noOfSlideController.text =
          cytoHistoModel.lisOptionalTestResult!.noOfSalid.toString();
    }
    // show three box
    if (widget.testAndResult.resultBoxType.toString() == '1') {
      return Column(
        children: [
          getTextFieldWidget(
            "Biopsy Number (Alphanumeric)",
            controller: _biopsyController,
            width: 280,
            textInputType: TextInputType.text,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: getTextFieldWidget("Number Of Blocks (Range 1-100)",
                controller: _noOfBlockController,
                width: 280,
                textInputType:
                    const TextInputType.numberWithOptions(decimal: false),
                textInputFormatter: [
                  NumberRangeInputFormatter(min: 1, max: 100)
                ]),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: getTextFieldWidget("Number Of Slides (Range 1-100)",
                controller: _noOfSlideController,
                width: 280,
                textInputType:
                    const TextInputType.numberWithOptions(decimal: false),
                textInputFormatter: [
                  NumberRangeInputFormatter(min: 1, max: 100)
                ]),
          ),
        ],
      );
    }
    //Show only Biopsy number
    else if (widget.testAndResult.resultBoxType.toString() == '2') {
      return Column(
        children: [
          getTextFieldWidget(
            "Biopsy Number (Alphanumeric)",
            controller: _biopsyController,
            width: 280,
            textInputType: TextInputType.text,
          ),
        ],
      );
    }
    //Show only Number of slides
    else if (widget.testAndResult.resultBoxType.toString() == '3') {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: getTextFieldWidget("Number Of Slides (Range 1-100)",
                controller: _noOfSlideController,
                width: 280,
                textInputType:
                    const TextInputType.numberWithOptions(decimal: false),
                textInputFormatter: [
                  NumberRangeInputFormatter(min: 1, max: 100)
                ]),
          ),
        ],
      );
    }
    // If no conditions match, return an empty Container or a suitable default
    return Container(); // Prevents returning null and throwing an error
  }

  Widget popupCloseWidget() {
    return Row(
      children: [
        const Text(
          "Cyto-Histo Details",
          style: TextStyle(color: LisColor.colorWhite),
        ),
        const Spacer(),
        ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => FractionallySizedBox(
                    widthFactor: .4,
                    child: Dialog(
                      child: HistoCytoAuditReportScreen(
                        testId: widget.testAndResult.test!.lisTestInformationId,
                        testName:
                            widget.testAndResult.test!.testName.toString(),
                      ),
                    )),
              ).then((value) => setState(() {}));
            },
            child: const Text("Audit")),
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

  Widget buttonContainerView() {
    return Column(
      children: [
        Align(
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 30,
                width: 120,
                child: ElevatedButton(
                  style: LisStyles.cancelButtonStyle,
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
              const SizedBox(
                width: 20,
              ),
              Visibility(
                visible: !getIsReadOnly(widget.testAndResult),
                child: SizedBox(
                  height: 30,
                  width: 120,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      "SAVE",
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      saveCytoHistoDetails(widget.testAndResult);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool getIsReadOnly(TestAndResult testAndResult) {
    if (testAndResult.result != null &&
        testAndResult.result!.approvedByDoctor != null &&
        testAndResult.result!.approvedByDoctor == true &&
        SharedPreferenceData().getRoleCode() == 3) {
      testAndResult.result!.isReadOnly = true;
      return true;
    } else if (testAndResult.result != null &&
        testAndResult.result!.publishedBy != null &&
        testAndResult.result!.publishedBy == "0") {
      testAndResult.result!.isReadOnly = true;
      return true;
    }
    return false;
  }

  void saveCytoHistoDetails(TestAndResult testAndResult) {
    //validation for all three box
    if (testAndResult.resultBoxType.toString() == '1') {
      if (_biopsyController.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, "Please enter biopsy number");
        return;
      }
      if (_noOfBlockController.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, "Please enter number of blocks");
        return;
      }

      if (_noOfSlideController.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, "Please enter number of slids");
        return;
      }

      if (int.parse(_noOfSlideController.text.toString().trim()) <
          testAndResult.histoCytoMinSlidesRequired!) {
        Commonfunctions.instance.showDialogOk(context,
            "The minimum required number of slides is ${testAndResult.histoCytoMinSlidesRequired}. You cannot enter less than the required number.");
        return;
      }

      if (int.parse(_noOfBlockController.text.toString().trim()) >
          int.parse(_noOfSlideController.text.toString().trim())) {
        Commonfunctions.instance.showDialogOk(context,
            "The number of blocks should not be gretter  than the required number of slides, which is ${_noOfSlideController.text.toString().trim()}.");
        return;
      }
    }

    if (testAndResult.resultBoxType.toString() == '2') {
      if (_biopsyController.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, "Please enter biopsy number");
        return;
      }
    }
    if (testAndResult.resultBoxType.toString() == '3') {
      if (_noOfSlideController.text.toString().trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, "Please enter number of slids");
        return;
      }

      if (int.parse(_noOfSlideController.text.toString().trim()) <
          testAndResult.histoCytoMinSlidesRequired!) {
        Commonfunctions.instance.showDialogOk(context,
            "The minimum required number of slides is ${testAndResult.histoCytoMinSlidesRequired!}. You cannot enter less than the required number.");
        return;
      }
    }

    // if (_biopsyController.text.trim().isEmpty) {
    //   Commonfunctions.instance
    //       .showDialogOk(context, "Please enter biopsy number");
    //   return;
    // }
    // if (testAndResult.resultBoxType.toString() == '1') {
    //   if (_noOfBlockController.text.trim().isEmpty) {
    //     Commonfunctions.instance
    //         .showDialogOk(context, "Please enter number of blocks");
    //     return;
    //   }
    // }
    // if (testAndResult.resultBoxType.toString() == '1') {
    //   if (_noOfSlideController.text.trim().isEmpty) {
    //     Commonfunctions.instance
    //         .showDialogOk(context, "Please enter number of slids");
    //     return;
    //   }
    // }
    // if (testAndResult.resultBoxType.toString() == '1') {
    //   if (int.parse(_noOfBlockController.text.toString().trim()) !=
    //       int.parse(_noOfSlideController.text.toString().trim())) {
    //     Commonfunctions.instance.showDialogOk(
    //         context, "Number of blocks and number of slides must be the same.");
    //     return;
    //   }
    // }

    Commonfunctions.instance.confirmationDialogYesNo(
        context, "Are you sure? you want to save or update cyto-histo details.",
        () {
      APIManager()
          .saveUpdateCytoHistoDetailsAPI(
              testAndResult.test!.lisBookingInfoId.toString(),
              testAndResult.test!.lisTestInformationId.toString(),
              _biopsyController.text.toString().trim(),
              _noOfBlockController.text.toString().trim().isEmpty
                  ? 0
                  : int.parse(_noOfBlockController.text.toString().trim()),
              _noOfSlideController.text.toString().trim().isEmpty
                  ? 0
                  : int.parse(_noOfSlideController.text.toString().trim()))
          .then((value) {
        if (value.statusCode == LisDimens.successCode) {
          Commonfunctions.instance.showDialogOk(
              context, "Cyto-Histo Details saved/updated successfully.",
              onOkClick: () {
            Navigator.pop(context, 1);
          });
        } else {
          Commonfunctions.instance.showDialogOk(context,
              "Unable to saved/updated Cyto-Histo Details please try again later",
              onOkClick: () {
            Navigator.of(context).pop();
          });
        }
      }).catchError((error) {
        Commonfunctions.instance.showDialogOk(context,
            "Unable to saved/updated Cyto-Histo Details. Please try again. Contact system administrator if the issue persist");
      }).onError((error, stackTrace) => Commonfunctions.instance.showDialogOk(
              context,
              "Unable to saved/updated Cyto-Histo Details. Please try again. Contact system administrator if the issue persist.\n\n$error"));
    }, null);
  }

  Widget getTextFieldWidget(String label,
      {TextEditingController? controller,
      double? width = 255,
      TextInputType? textInputType,
      List<TextInputFormatter>? textInputFormatter}) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(
            height: 5,
          ),
          TextField(
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            controller: controller,
            keyboardType: textInputType,
            inputFormatters: textInputFormatter,
            decoration: const InputDecoration(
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
        ],
      ),
    );
  }
}
