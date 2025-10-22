import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class RejectTestScreen extends StatefulWidget {
  const RejectTestScreen({
    super.key,
  });

  @override
  State<RejectTestScreen> createState() => _RejectTestScreenState();
}

class _RejectTestScreenState extends State<RejectTestScreen> {
  String selectedRejectionReason = "Hemolysed sample";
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
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                remarkCloseWidget(),
                const Divider(
                  color: Colors.white12,
                ),
                const SizedBox(height: 10),
                getPatientTypeDropDown(),
                const SizedBox(height: 50),
                buttonContainerView(),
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
          "Reject Test",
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

  Widget getPatientTypeDropDown() {
    return SizedBox(
      width: 300,
      height: 40,
      child: DropdownButtonFormField<String>(
        value: selectedRejectionReason,
        decoration: LisStyles.dropDownWhiteButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items: Commonfunctions.instance.getRejectReasonList
            .map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: LisStyles.dropDownButtonMenuItemsTextStyle,
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            selectedRejectionReason = value!;
          });
        },
      ),
    );
  }

  Widget buttonContainerView() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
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
              SizedBox(
                height: 30,
                width: 120,
                child: ElevatedButton(
                  style: LisStyles.submitButtonStyle,
                  child: const Text(
                    "OK",
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    Commonfunctions.instance.confirmationDialogYesNo(context,
                        "Are you sure? you want to reject selected test.", () {
                      Navigator.pop(context, selectedRejectionReason);
                    }, null);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
