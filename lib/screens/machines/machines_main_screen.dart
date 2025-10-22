import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/interface_engine/requests/machine_status_update_request.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';
import 'package:lis_desktop_app/models/sync_machine_response.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/machine_test_details_screen.dart';
import 'package:lis_desktop_app/screens/machines/add_machin.dart';
import 'package:lis_desktop_app/screens/machines/edit_machine.dart';
import 'package:lis_desktop_app/storage/lab_machine_storage.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';

class MachinesMainScreen extends StatefulWidget {
  const MachinesMainScreen({super.key});

  @override
  State<MachinesMainScreen> createState() => _MachinesMainScreenState();
}

class _MachinesMainScreenState extends State<MachinesMainScreen> {
  bool isLoaderVisible = false;

  // APIManager().getAllAnalysersForCenter()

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
    return FutureBuilder(
        future: APIManager().getAllAnalysersForCenter(),
        builder: ((context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(LisColor.secondaryColor),
            ));
          } else if (snapshot.hasError) {
            return Center(child: Text('Machine not found: ${snapshot.error}'));
          } else {
            final data = snapshot.data!;
            for (Analyser a in data.machineDataList!) {
              AnalyserStore.instance.addAnalyser(a);
            }

            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _getMachinesList(data),
            );
          }
        }));

    // return ValueListenableBuilder(
    //   valueListenable: AnalyserStore.instance.getListenable(),
    //   builder: (context, value, child) {
    //     return Wrap(
    //       spacing: 10,
    //       runSpacing: 10,
    //       children: _getMachinesList(),
    //     );
    //   },
    // );
  }

  List<Widget> _getMachinesList(AnalyserListResponse analyserListResponse) {
    List<Widget> machines = [];
    if (SharedPreferenceData().getRoleCode() == LisConstants.admin) {
      machines.add(_getAddMachineWidget());
    }

    for (Analyser m in analyserListResponse.machineDataList!) {
      machines.add(_getMachineWidget(m));
    }

    return machines;
  }

  Widget _getMachineWidget(Analyser machine) {
    MachineStatusUpdateRequest? status =
        MemCache().getMachineStatus(machine.machineId!);
    String statusMessage = "Unknown Status";

    if (status != null && status.statusMessage != null) {
      statusMessage = status.statusMessage!;
    }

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
          showDialog(
              context: context,
              builder: (context) => Dialog(
                    child: MachineTestDetailsScreen(
                      labMachine: machine,
                    ),
                  ));
        },
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      machine.machineName.toString(),
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                      maxLines: 1,
                    ),
                  ),
                  if (SharedPreferenceData().getRoleCode() ==
                      LisConstants.admin)
                    _morePopup(machine),
                ],
              ),
              Text(
                "${machine.connectionMedium.toString()}, ${getConnectionMedium(machine)}",
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(
                height: 5,
              ),
              Container(
                height: 5,
                decoration: BoxDecoration(color: getMachineStatusColor(status)),
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                statusMessage,
                style: TextStyle(
                    fontSize: 12, color: getMachineStatusColor(status)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _morePopup(Analyser machine) {
    return PopupMenuButton<String>(
        color: LisColor.backgroundColorDark,
        icon: const Icon(Icons.more_vert, color: Colors.white),
        itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: "Edit Machine",
                child: Text(
                  "Edit Machine",
                  style: LisStyles.fontWeight500FontSize16,
                ),
              ),
              const PopupMenuItem(
                value: "Delete Machine",
                child: Text(
                  "Delete Machine",
                  style: LisStyles.fontWeight500FontSize16,
                ),
              ),
            ],
        onSelected: (value) {
          switch (value) {
            case ('Edit Machine'):
              debugPrint("Machine ID ${machine.machineId}");
              showDialog(
                  context: context,
                  builder: (context) => Dialog(
                        child: EditMachine(
                          machine: machine,
                        ),
                      )).then((value) {
                setState(() {});
              });
              break;
            case ('Delete Machine'):
              Commonfunctions.instance.confirmationDialogYesNo(
                  context, LisString.deleteMachineMessage, () {
                deleteMachineAPI(
                    machine.labId.toString(), machine.machineId.toString());
              }, null);
              break;
          }
        });
  }

  Color getMachineStatusColor(MachineStatusUpdateRequest? status) {
    if (status != null) {
      switch (status.statusCode) {
        case 1:
          return LisColor.successColor;
        case 2:
          return LisColor.infoColor;
        case -1:
          return LisColor.errorColor;
        default:
          return LisColor.warningColor;
      }
    }

    return Colors.amberAccent;
  }

  String getConnectionMedium(Analyser m) {
    if (m.connectionMedium == "Serial") {
      return m.serialPortName.toString();
    }

    return "${m.ipAddress.toString()}:${m.portNumber}";
  }

  Widget _getAddMachineWidget() {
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
          showDialog(
              context: context,
              builder: (context) => const Dialog(
                    child: AddMachine(),
                  )).then((value) {
            setState(() {});
          });
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.add_box,
              color: Colors.white,
              size: 32,
            ),
            SizedBox(
              width: 20,
            ),
            Text(
              "Add New Machine",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  deleteMachineAPI(String labId, String machineId) {
    APIManager()
        .deleteMachine(labId: labId, machineId: machineId)
        .then((value) {
      setState(() {});

      if (value.statusCode == 1) {
        AnalyserStore.instance.deleteAnalyser(machineId);
      } else {
        showOkDialog(context,
            "Unable to delete machine. Please try again. Contact system administrator if the issue persist");
      }
    }).catchError((_) {
      showOkDialog(context,
          "Unable to delete machine. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) {
      showOkDialog(context,
          "Unable to delete machine. Please try again. Contact system administrator if the issue persist.\n\n$error");
    });
  }
}
