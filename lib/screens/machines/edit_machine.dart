import 'package:autocomplete_textfield/autocomplete_textfield.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/equipment_model.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/machine_master_store.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class EditMachine extends StatefulWidget {
  final Analyser machine;
  const EditMachine({super.key, required this.machine});

  @override
  State<EditMachine> createState() => _EditMachineState();
}

class _EditMachineState extends State<EditMachine> {
  final Box<Analyser> _storageBox =
      Hive.box<Analyser>(StorageDefs.machinesList);
  final Box appSettingsStorageBox = Hive.box(StorageDefs.appSettings);
  TextEditingController machineNameContorller = TextEditingController();
  TextEditingController instrumentIdContorller = TextEditingController();
  TextEditingController hostIdContorller = TextEditingController();
  MasterEquipment? selectedMasterMachine;
  String selectedCommunicationDirection = "Uni-D";
  String selectedCommunicationMedium = "Serial";

  TextEditingController serailPortNameContorller = TextEditingController();
  int selectedBaudRateValue = 9600;
  int selectedDataBitsValue = 8;
  String selectedParityValue = "None";

  TextEditingController ipAddressContorller = TextEditingController();
  TextEditingController portNumberContorller = TextEditingController();
  String selectedConnectionType = "Server";

  double labelFieldMargin = 8;
  double fieldsMargin = 10;
  bool isLoaderVisible = false;
  bool isEditable = false;

  GlobalKey<AutoCompleteTextFieldState<String>> key = GlobalKey();
  List<MasterEquipment>? masterEqipuments;

  @override
  void initState() {
    super.initState();

    masterEqipuments = MasterMachineStore.instance.getAllMasterMachines();

    setMachineData();
  }

  MasterEquipment? _findSelectedMasterEquipment() {
    MasterEquipment? masterEquipment;
    for (var masterUqp in masterEqipuments!) {
      if (masterUqp.equipmentId == widget.machine.equipmentId) {
        return masterUqp;
      }
    }

    return masterEquipment;
    // return masterEqipuments!.firstWhere(
    //     (element) => element.equipmentId == widget.machine.equipmentId);
  }

  setMachineData() {
    machineNameContorller.text = widget.machine.machineName.toString();
    selectedMasterMachine = _findSelectedMasterEquipment();
    instrumentIdContorller.text = widget.machine.instrumentId.toString();
    hostIdContorller.text = widget.machine.hostId.toString();
    selectedCommunicationDirection =
        widget.machine.communicationDirection.toString();
    selectedCommunicationMedium = widget.machine.connectionMedium.toString();
    serailPortNameContorller.text = widget.machine.serialPortName.toString();
    selectedBaudRateValue = int.parse(widget.machine.baudRate.toString());
    selectedDataBitsValue = int.parse(widget.machine.dataBit.toString());
    selectedParityValue = widget.machine.parity.toString();
    ipAddressContorller.text = widget.machine.ipAddress.toString();
    portNumberContorller.text = widget.machine.portNumber.toString();
    selectedConnectionType = widget.machine.connectionType.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Container(
            width: 640,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(32)),
              color: LisColor.backgroundColorLight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Edit Machine",
                      style:
                          TextStyle(color: LisColor.colorWhite, fontSize: 24),
                    ),
                    const Text(
                      "Please ensure all the information being provided must match with the machine configuration",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    const Divider(
                      color: Colors.white30,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    getEditMachineView(),
                    const SizedBox(
                      height: 30,
                    ),
                    isEditable
                        ? buttonContainerView()
                        : buttonEditorCancelWidget(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buttonEditorCancelWidget() {
    return SizedBox(
      height: 60,
      width: 640,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      'Edit',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      isEditable = true;
                      setState(() {});
                    },
                  ),
                ),
              ),
              const SizedBox(
                width: 50,
              ),
              Expanded(
                child: SizedBox(
                  height: 55,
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buttonContainerView() {
    return SizedBox(
      height: 60,
      width: 640,
      child: Column(
        children: [
          Visibility(
            visible: !isLoaderVisible,
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 55,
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
                ),
                const SizedBox(
                  width: 50,
                ),
                Expanded(
                  child: SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      style: LisStyles.submitButtonStyle,
                      child: const Text(
                        'SAVE',
                        style: TextStyle(color: LisColor.colorWhite),
                      ),
                      onPressed: () {
                        editMachineValidation();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Visibility(
            visible: isLoaderVisible,
            child: const Row(
              children: [
                Text(
                  "Saving, please wait...",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Analyser> getMachines() {
    return _storageBox.values.toList();
  }

  editMachineValidation() {
    if (selectedCommunicationMedium == "Serial") {
      if (machineNameContorller.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, LisString.machineNameValidationMessage);
      } else if (selectedMasterMachine == null) {
        Commonfunctions.instance
            .showDialogOk(context, LisString.machineTypeValidationMessage);
      } else if (instrumentIdContorller.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, "Please enter instrument id");
      } else if (hostIdContorller.text.trim().isEmpty) {
        Commonfunctions.instance.showDialogOk(context, "Please enter host id");
      } else if (serailPortNameContorller.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, LisString.machineSerialPortNameValidation);
      } else if (isSerialPortNameAdded(serailPortNameContorller.text.trim(),
          widget.machine.machineId.toString())) {
        Commonfunctions.instance.showDialogOk(
            context, "This serial port name already added in other machine");
      } else {
        Commonfunctions.instance
            .confirmationDialogYesNo(context, LisString.editMachineMessage, () {
          editMachine();
        }, null);
      }
    } else if (selectedCommunicationMedium == "Lan") {
      if (machineNameContorller.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, LisString.machineNameValidationMessage);
      } else if (selectedMasterMachine == null) {
        Commonfunctions.instance
            .showDialogOk(context, LisString.machineTypeValidationMessage);
      } else if (instrumentIdContorller.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, "Please enter instrument id");
      } else if (hostIdContorller.text.trim().isEmpty) {
        Commonfunctions.instance.showDialogOk(context, "Please enter host id");
      }
      // else if (ipAddressContorller.text.trim().isEmpty) {
      //   Commonfunctions.instance
      //       .showDialogOk(context, LisString.ipAddressValidation);
      // }
      else if (portNumberContorller.text.trim().isEmpty) {
        Commonfunctions.instance
            .showDialogOk(context, LisString.portNumberValidation);
      } else if (isPortNumberAdded(portNumberContorller.text.trim(),
          widget.machine.machineId.toString())) {
        Commonfunctions.instance.showDialogOk(
            context, "This port number already added in other machine");
      } else {
        Commonfunctions.instance
            .confirmationDialogYesNo(context, LisString.editMachineMessage, () {
          editMachine();
        }, null);
      }
    }
  }

  bool isSerialPortNameAdded(String serialPortName, String machineId) {
    for (var machine in getMachines()) {
      if (machineId != machine.machineId &&
          machine.serialPortName == serialPortName) {
        return true;
      }
    }
    return false;
  }

  bool isPortNumberAdded(String portNumber, String machineId) {
    for (var machine in getMachines()) {
      if (machineId != machine.machineId && machine.portNumber == portNumber) {
        return true;
      }
    }
    return false;
  }

  Widget getEditMachineView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Machine Name",
          style: TextStyle(color: Colors.white38, fontSize: 14),
        ),
        SizedBox(
          height: labelFieldMargin,
        ),
        TextField(
          enabled: isEditable,
          cursorColor: Colors.white,
          style: const TextStyle(color: Colors.white),
          controller: machineNameContorller,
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
        SizedBox(
          height: fieldsMargin,
        ),
        const Text(
          "Machine Type",
          style: TextStyle(color: Colors.white38, fontSize: 14),
        ),
        SizedBox(
          height: labelFieldMargin,
        ),
        SizedBox(
          height: LisDimens.dropDownButtonHeight,
          child: IgnorePointer(
            ignoring: !isEditable,
            child: DropdownButtonFormField<MasterEquipment>(
              decoration: LisStyles.dropDownButtonDecoration,
              value: selectedMasterMachine,
              style: LisStyles.dropDownButtonTextStyle,
              iconEnabledColor: Colors.white,
              isExpanded: true,
              dropdownColor: LisColor.backgroundColorDark,
              items: masterEqipuments!.map<DropdownMenuItem<MasterEquipment>>(
                  (MasterEquipment value) {
                return DropdownMenuItem<MasterEquipment>(
                  value: value,
                  child: Text(
                    value.equipmentName!,
                    style: LisStyles.dropDownButtonMenuItemsTextStyle,
                  ),
                );
              }).toList(),
              onChanged: (MasterEquipment? value) {
                setState(() {
                  selectedMasterMachine = value;
                });
              },
            ),
          ),
        ),
        SizedBox(
          height: labelFieldMargin,
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Instrument Id",
                    style: TextStyle(color: Colors.white38, fontSize: 14),
                  ),
                  SizedBox(
                    height: labelFieldMargin,
                  ),
                  IgnorePointer(
                    ignoring: !isEditable,
                    child: TextField(
                      cursorColor: Colors.white,
                      style: const TextStyle(color: Colors.white),
                      controller: instrumentIdContorller,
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
                  ),
                ],
              ),
            ),
            SizedBox(
              width: labelFieldMargin,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Host Id",
                    style: TextStyle(color: Colors.white38, fontSize: 14),
                  ),
                  SizedBox(
                    height: labelFieldMargin,
                  ),
                  IgnorePointer(
                    ignoring: !isEditable,
                    child: TextField(
                      cursorColor: Colors.white,
                      style: const TextStyle(color: Colors.white),
                      controller: hostIdContorller,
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
                  ),
                ],
              ),
            )
          ],
        ),
        const Visibility(
          visible: false,
          child: Text(
            "Communication Direction",
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
        // SizedBox(
        //   height: labelFieldMargin,
        // ),
        Visibility(
          visible: false,
          child: SizedBox(
            height: LisDimens.dropDownButtonHeight,
            child: IgnorePointer(
              ignoring: !isEditable,
              child: DropdownButtonFormField<String>(
                dropdownColor: LisColor.backgroundColorDark,
                decoration: LisStyles.dropDownButtonDecoration,
                value: selectedCommunicationDirection,
                isExpanded: true,
                style: LisStyles.dropDownButtonTextStyle,
                iconEnabledColor: Colors.white,
                items: Commonfunctions.instance.getListCommunicationType
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: LisStyles.dropDownButtonMenuItemsTextStyle,
                    ),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    selectedCommunicationDirection = value.toString();
                  });
                },
              ),
            ),
          ),
        ),
        SizedBox(
          height: fieldsMargin,
        ),
        const Text(
          "Communication Medium",
          style: TextStyle(color: Colors.white38, fontSize: 14),
        ),
        SizedBox(
          height: labelFieldMargin,
        ),
        SizedBox(
          height: LisDimens.dropDownButtonHeight,
          child: IgnorePointer(
            ignoring: !isEditable,
            child: DropdownButtonFormField<String>(
              dropdownColor: LisColor.backgroundColorDark,
              decoration: LisStyles.dropDownButtonDecoration,
              value: selectedCommunicationMedium,
              isExpanded: true,
              style: LisStyles.dropDownButtonTextStyle,
              iconEnabledColor: Colors.white,
              items: Commonfunctions.instance.getListConnectionMode
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value,
                    style: LisStyles.dropDownButtonMenuItemsTextStyle,
                  ),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  selectedCommunicationMedium = value.toString();
                });
              },
            ),
          ),
        ),
        selectedCommunicationMedium == "Serial"
            ? getSerialModeView()
            : getLanModeView(),
      ],
    );
  }

  Widget getSerialModeView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: fieldsMargin,
        ),
        const Text(
          "Serial Port Name",
          style: TextStyle(color: Colors.white38, fontSize: 14),
        ),
        SizedBox(
          height: labelFieldMargin,
        ),
        IgnorePointer(
          ignoring: !isEditable,
          child: SimpleAutoCompleteTextField(
            key: key,
            suggestions: MemCache().getSerialPortNames(),
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            controller: serailPortNameContorller,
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
        ),
        SizedBox(
          height: fieldsMargin,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Baud Rate",
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
                SizedBox(
                  height: labelFieldMargin,
                ),
                SizedBox(
                  width: 250,
                  height: LisDimens.dropDownButtonHeight,
                  child: IgnorePointer(
                    ignoring: !isEditable,
                    child: DropdownButtonFormField(
                      dropdownColor: LisColor.backgroundColorDark,
                      decoration: LisStyles.dropDownButtonDecoration,
                      value: selectedBaudRateValue,
                      style: LisStyles.dropDownButtonTextStyle,
                      iconEnabledColor: Colors.white,
                      isExpanded: true,
                      isDense: true,
                      items: Commonfunctions.instance.getListBaudRate
                          .map<DropdownMenuItem<int>>((int value) {
                        return DropdownMenuItem<int>(
                          value: value,
                          child: Text(
                            value.toString(),
                            style: LisStyles.dropDownButtonMenuItemsTextStyle,
                          ),
                        );
                      }).toList(),
                      onChanged: (int? value) {
                        setState(() {
                          selectedBaudRateValue = value!;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Data Bits",
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
                SizedBox(
                  height: labelFieldMargin,
                ),
                SizedBox(
                  width: 250,
                  height: LisDimens.dropDownButtonHeight,
                  child: IgnorePointer(
                    ignoring: !isEditable,
                    child: DropdownButtonFormField(
                      dropdownColor: LisColor.backgroundColorDark,
                      decoration: LisStyles.dropDownButtonDecoration,
                      value: selectedDataBitsValue,
                      style: LisStyles.dropDownButtonTextStyle,
                      iconEnabledColor: Colors.white,
                      isExpanded: true,
                      isDense: true,
                      items: Commonfunctions.instance.getDataBitsList
                          .map<DropdownMenuItem<int>>((int value) {
                        return DropdownMenuItem<int>(
                          value: value,
                          child: Text(
                            value.toString(),
                            style: LisStyles.dropDownButtonMenuItemsTextStyle,
                          ),
                        );
                      }).toList(),
                      onChanged: (int? value) {
                        setState(() {
                          selectedDataBitsValue = value!;
                        });
                      },
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
        SizedBox(
          height: fieldsMargin,
        ),
        const Text(
          "Parity",
          style: TextStyle(color: Colors.white38, fontSize: 14),
        ),
        SizedBox(
          height: labelFieldMargin,
        ),
        SizedBox(
          height: LisDimens.dropDownButtonHeight,
          child: IgnorePointer(
            ignoring: !isEditable,
            child: DropdownButtonFormField(
              dropdownColor: LisColor.backgroundColorDark,
              decoration: LisStyles.dropDownButtonDecoration,
              value: selectedParityValue,
              style: LisStyles.dropDownButtonTextStyle,
              iconEnabledColor: Colors.white,
              isExpanded: true,
              isDense: true,
              items: Commonfunctions.instance.getListParity
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value,
                    style: LisStyles.dropDownButtonMenuItemsTextStyle,
                  ),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  selectedParityValue = value!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget getLanModeView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SizedBox(
        //   height: fieldsMargin,
        // ),
        const Visibility(
          visible: false,
          child: Text(
            "IP Address",
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
        // SizedBox(
        //   height: labelFieldMargin,
        // ),
        Visibility(
          visible: false,
          child: TextField(
            enabled: isEditable,
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            controller: ipAddressContorller,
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
        ),
        SizedBox(
          height: fieldsMargin,
        ),
        const Text(
          "Port Number",
          style: TextStyle(color: Colors.white38, fontSize: 14),
        ),
        SizedBox(
          height: labelFieldMargin,
        ),
        TextField(
          enabled: isEditable,
          cursorColor: Colors.white,
          style: const TextStyle(color: Colors.white),
          controller: portNumberContorller,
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
        // SizedBox(
        //   height: fieldsMargin,
        // ),
        const Visibility(
          visible: false,
          child: Text(
            "Connection Type",
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
        // SizedBox(
        //   height: labelFieldMargin,
        // ),
        Visibility(
          visible: false,
          child: SizedBox(
            height: LisDimens.dropDownButtonHeight,
            child: IgnorePointer(
              ignoring: !isEditable,
              child: DropdownButtonFormField<String>(
                decoration: LisStyles.dropDownButtonDecoration,
                value: selectedConnectionType,
                style: LisStyles.dropDownButtonTextStyle,
                iconEnabledColor: Colors.white,
                isExpanded: true,
                dropdownColor: LisColor.backgroundColorDark,
                items: Commonfunctions.instance.getListLanType
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: LisStyles.dropDownButtonMenuItemsTextStyle,
                    ),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    selectedConnectionType = value.toString();
                  });
                },
              ),
            ),
          ),
        ),
        SizedBox(
          height: fieldsMargin,
        ),
      ],
    );
  }

  editMachine() {
    Analyser labMachine = Analyser();
    labMachine.machineName = machineNameContorller.text;
    labMachine.instrumentId = instrumentIdContorller.text.trim();
    labMachine.hostId = hostIdContorller.text.trim();

    labMachine.equipmentId = selectedMasterMachine!.equipmentId;
    labMachine.equipmentName = selectedMasterMachine!.equipmentName;
    labMachine.equipmentCode = selectedMasterMachine!.equipmentCode.toString();

    labMachine.connectionMedium = selectedCommunicationMedium;
    labMachine.baudRate = selectedBaudRateValue.toString();
    labMachine.communicationDirection = selectedCommunicationDirection;
    labMachine.dataBit = selectedDataBitsValue.toString();

    labMachine.ipAddress = ipAddressContorller.text;

    labMachine.parity = selectedParityValue;
    labMachine.portNumber = portNumberContorller.text;
    labMachine.serialPortName = serailPortNameContorller.text;

    labMachine.connectionType = selectedConnectionType;

    labMachine.machineId = widget.machine.machineId;
    labMachine.centerId = SharedPreferenceData().getCenterID();
    labMachine.systemCode = appSettingsStorageBox
        .get(StorageDefs.fieldSystemCode, defaultValue: "");

    setState(() {
      isLoaderVisible = true;
    });

    APIManager().editMachine(labMachine).then((value) {
      setState(() {
        isLoaderVisible = false;
      });

      if (value.statusCode == 1) {
        //Update machine in local database
        _storageBox.put(labMachine.machineId, labMachine);
        Navigator.pop(context);
      } else {
        _storageBox.put(labMachine.machineId, labMachine);
        //Navigator.pop(context);
        showOkDialog(context,
            "Unable to edit machine. Please try again. Contact system administrator if the issue persist");
      }
    }).catchError((_) {
      setState(() {
        isLoaderVisible = false;
      });
      _storageBox.put(labMachine.machineId, labMachine);
      //Navigator.pop(context);
      showOkDialog(context,
          "Unable to edit machine. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) {
      setState(() {
        isLoaderVisible = false;
      });
      _storageBox.put(labMachine.machineId, labMachine);
      //Navigator.pop(context);
      showOkDialog(context,
          "Unable to edit machine. Please try again. Contact system administrator if the issue persist.\n\n$error");
    });
  }
}
