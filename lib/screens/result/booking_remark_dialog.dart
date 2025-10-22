import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/patient.dart';

class BookingRemarkDialog extends StatefulWidget {
  final Patient patient;
  const BookingRemarkDialog({super.key, required this.patient});

  @override
  State<BookingRemarkDialog> createState() => _BookingRemarkDialogScreenState();
}

class _BookingRemarkDialogScreenState extends State<BookingRemarkDialog> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Stack(
          children: [
            Column(
              children: [
                historyCloseWidget(),
                const Divider(
                  color: Colors.white12,
                ),
                remarkView(widget.patient.bookingAttachmentId!),
                // const Divider(
                //   color: Colors.white12,
                // ),

                const SizedBox(height: 50),
              ],
            ),
            Align(
              alignment: Alignment
                  .bottomCenter, // Aligns button to the bottom of the screen
              child: ElevatedButton(
                style: LisStyles.cancelButtonStyle,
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
    );
  }

  Widget historyCloseWidget() {
    return Row(
      children: [
        const Text(
          "Booking Remark",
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

  Widget remarkView(List<String> remarkList) {
    return Flexible(
      child: SingleChildScrollView(
        child: Visibility(
          visible: widget.patient.bookingRemark != null,
          child: Column(
            children: [
              Container(
                  alignment: Alignment.centerLeft,
                  child: Text(widget.patient.bookingRemark.toString(),
                      textAlign: TextAlign.left,
                      style: const TextStyle(color: Colors.white, fontSize: 12))
                  // child: const Text(
                  //     "dsf sdf dsfs asdf asfas asf asdfa asfa dsff asdf asdfa dfas asf asf asfas asdfadsfadsf asdfjas lkasjdf askjfh askljfh aksjdfh kasdhf asklhf ashdfakshf aksjd kjasf asjkfkasdd kasjdhfkadshfkas asdjkfhhhads   dslkjfhakds fkasdh  askdjhf askhf  kjsdhfka sskh  alkkhf kajsf asjdhf  sadjk akjsjfka  akjsdhffjashhffha a  akljhff lakhffa  akjjdf akfa a asdhf aklh akfka kjj a kjsdhff alskf akljhfkjs asjk  kdshfkdh jadskh uhhfkjjfeiu kj  sdkjkadshfka h lkjasdfjh lkjahf lkjhasdlkjfhehklhfpi asdkjhffpadfkeenfk kh kasdhfka lkas khpqekhf[ioqfkasdi oirk u8ewkfakdsufoah kash fpahkashf poakeh kasdh askjhf akh fpeh kasddnfka a adsflkjas dsjkl lkk aslkjf ;akl;ak ;las a;sdff as;fj;a lk;aflka a;l adklfa fklkajjfka afalkf ;asklfjei ;asffkadhffioefkl;j[oifuao[jf;lashpioadjfl anljf al;jf;alf a;ljf ;lasjfljflkasjfassnfshf,snfsdhfdkjf hfldkdnnfeiiejfkl asdskl;uidfjainekfjidsjffa; l;a ka;shfad a;kkfidenehhhjidja [oosdihhjjdfidh ]]]]",
                  //     textAlign: TextAlign.left,
                  //     style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
