import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/screens/patients/patient_history_dialog.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class PatientInfoHeader extends StatelessWidget {
  final Patient patient;
  const PatientInfoHeader({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: LisColor.backgroundColorDark,
        border: Border.all(
          color: Colors.white70,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            splashRadius: 0.1,
            iconSize: 10,
            onPressed: () {
              if (patient.bookingAttachmentId != null &&
                  patient.bookingAttachmentId!.isNotEmpty) {
                showDialog(
                  context: context,
                  builder: (context) => FractionallySizedBox(
                    widthFactor: .4,
                    child: Dialog(
                      child: PatientHistoryDialog(
                        patient: patient,
                      ),
                    ),
                  ),
                );
              } else {
                Commonfunctions.instance
                    .showDialogOk(context, 'No booking remarks found');
              }
            },
            icon: const Icon(
              Icons.info_outline,
              color: Colors.amber,
              size: 23,
            ),
          ),
          Text(
            'Order Number: ${patient.orderNumber}',
            style: const TextStyle(color: LisColor.successColor),
          ),
          Text(
            'Patient Name: ${patient.firstName} ${patient.lastName}',
            style: const TextStyle(color: LisColor.successColor),
          ),
          Text(
            'Age: ${patient.age}',
            style: const TextStyle(color: LisColor.successColor),
          ),
          Text(
            'Gender: ${patient.gender}',
            style: const TextStyle(color: LisColor.successColor),
          ),
        ],
      ),
    );
  }
}
