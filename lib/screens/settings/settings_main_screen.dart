import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class SettingsMainScreen extends StatefulWidget {
  const SettingsMainScreen({super.key});

  @override
  State<SettingsMainScreen> createState() => _SettingsMainScreenState();
}

class _SettingsMainScreenState extends State<SettingsMainScreen> {
  final Box _storageBox = Hive.box(StorageDefs.appSettings);

  final TextEditingController _ipAddressController = TextEditingController();
  final TextEditingController _masterIpAddressController =
      TextEditingController();
  final TextEditingController _masterPortAddressController =
      TextEditingController();
  final TextEditingController _portController = TextEditingController();
  final TextEditingController _helperUserNameController =
      TextEditingController();
  final TextEditingController _helperPasswordController =
      TextEditingController();
  final TextEditingController _interfaceEnginePortController =
      TextEditingController();
  final TextEditingController _systemCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();

    String interfaceEngineIpAddress = "localhost";
    interfaceEngineIpAddress =
        MemCache().getFromCache(StorageDefs.fieldInterfaceEngineHost);

    _ipAddressController.text = interfaceEngineIpAddress;
    _portController.text =
        _storageBox.get(StorageDefs.fieldLocalServerPort, defaultValue: "8988");
    _helperUserNameController.text = _storageBox
        .get(StorageDefs.fieldHelperUserName, defaultValue: "helper");
    _helperPasswordController.text = _storageBox
        .get(StorageDefs.fieldHelperPassword, defaultValue: "12345678");
    _masterIpAddressController.text =
        _storageBox.get(StorageDefs.fieldMasterIP, defaultValue: "");
    _masterPortAddressController.text =
        _storageBox.get(StorageDefs.fieldMasterPort, defaultValue: "8988");
    _interfaceEnginePortController.text = _storageBox
        .get(StorageDefs.fieldInterfaceEnginePort, defaultValue: "8987");
    _systemCodeController.text =
        _storageBox.get(StorageDefs.fieldSystemCode, defaultValue: "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Container(
          alignment: Alignment.topCenter,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            color: Color.fromARGB(128, 33, 47, 60),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: SizedBox(
                width: 640, child: SingleChildScrollView(child: buildScreen())),
          )),
    );
  }

  Widget buildScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Application Configuration",
          style: TextStyle(
              fontSize: 26, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(
          height: 25,
        ),
        Row(
          children: [
            const Text(
              "Master Tests Configuration",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const Spacer(),
            Expanded(
              child: ElevatedButton(
                style: LisStyles.submitButtonStyle,
                child: const Text(
                  'MANAGE',
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                onPressed: () {},
              ),
            ),
          ],
        ),
        const Divider(
          color: Colors.white24,
        ),
        Row(
          children: [
            const Text(
              "Helper Mode",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const Spacer(),
            Switch(
              activeColor: Colors.blueAccent,
              activeTrackColor: Colors.blueGrey.shade700,
              value: _storageBox.get(StorageDefs.fieldSlaveMode,
                  defaultValue: false),
              onChanged: (changed) {
                setState(() {
                  _storageBox.put(StorageDefs.fieldSlaveMode, changed);
                });
              },
            ),
          ],
        ),
        Visibility(
          visible:
              _storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: const Text(
            "'Helper mode' is a restricted mode of operation for the application where certain functionality is disabled. When in this mode, the application acts as a 'view only' client, allowing only to view data but not make any changes to it, such as adding, editing, or deleting information. Additionally, the ability to manually book tests will depend on the settings of the master application.",
            style: TextStyle(color: Colors.redAccent, fontSize: 12),
          ),
        ),
        Visibility(
          visible:
              !_storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: Row(
            children: [
              const Text(
                "IP Address for helpers",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              SizedBox(
                width: 200,
                height: 40,
                child: TextField(
                  maxLength: 16,
                  readOnly: true,
                  controller: _ipAddressController,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    counterText: "",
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
        Visibility(
          visible:
              !_storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: Row(
            children: [
              const Text(
                "Port Number",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              SizedBox(
                width: 200,
                height: 40,
                child: TextField(
                  maxLength: 4,
                  controller: _portController,
                  readOnly: false,
                  keyboardType: TextInputType.number,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    counterText: "",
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
                  onChanged: (value) {
                    _storageBox.put(StorageDefs.fieldLocalServerPort, value);
                  },
                ),
              )
            ],
          ),
        ),
        Visibility(
          visible:
              _storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: Row(
            children: [
              const Text(
                "Master System IP Address",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              SizedBox(
                  width: 200,
                  height: 40,
                  child: TextField(
                    maxLength: 16,
                    controller: _masterIpAddressController,
                    textAlignVertical: TextAlignVertical.center,
                    cursorColor: Colors.white,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      counterText: "",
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
                    onChanged: (value) {
                      _storageBox.put(StorageDefs.fieldMasterIP, value);
                    },
                  ))
            ],
          ),
        ),
        Visibility(
          visible:
              _storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: Row(
            children: [
              const Text(
                "Master System Port Number",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              SizedBox(
                width: 200,
                height: 40,
                child: TextField(
                  maxLength: 4,
                  controller: _portController,
                  readOnly: false,
                  keyboardType: TextInputType.number,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    counterText: "",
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
                  onChanged: (value) {
                    _storageBox.put(StorageDefs.fieldMasterPort, value);
                  },
                ),
              ),
            ],
          ),
        ),
        Visibility(
          visible:
              !_storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: Row(
            children: [
              const Text(
                "Helper User Name",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              SizedBox(
                width: 200,
                height: 40,
                child: TextField(
                  maxLength: 16,
                  controller: _helperUserNameController,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    counterText: "",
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
                  onChanged: (value) {
                    _storageBox.put(StorageDefs.fieldHelperUserName, value);
                  },
                ),
              ),
            ],
          ),
        ),
        Visibility(
          visible:
              !_storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: Row(
            children: [
              const Text(
                "Helper Password",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              SizedBox(
                width: 200,
                height: 40,
                child: TextField(
                  maxLength: 16,
                  obscureText: true,
                  autocorrect: false,
                  controller: _helperPasswordController,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    counterText: "",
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
                  onChanged: (value) {
                    _storageBox.put(StorageDefs.fieldHelperPassword, value);
                  },
                ),
              ),
            ],
          ),
        ),
        Visibility(
          visible:
              !_storageBox.get(StorageDefs.fieldSlaveMode, defaultValue: false),
          child: Row(
            children: [
              const Text(
                "Helper Can Book Tests Manually",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              Switch(
                activeColor: Colors.blueAccent,
                activeTrackColor: Colors.blueGrey.shade700,
                value: _storageBox.get(StorageDefs.fieldCanHelperBook,
                    defaultValue: false),
                onChanged: (changed) {
                  setState(() {
                    _storageBox.put(StorageDefs.fieldCanHelperBook, changed);
                  });
                },
              ),
            ],
          ),
        ),
        const Divider(
          color: Colors.white24,
        ),
        Row(
          children: [
            const Text(
              "Interface Engine Port Number",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const Spacer(),
            SizedBox(
              width: 200,
              height: 40,
              child: TextField(
                maxLength: 4,
                controller: _interfaceEnginePortController,
                readOnly: false,
                keyboardType: TextInputType.number,
                textAlignVertical: TextAlignVertical.center,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  counterText: "",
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
                onChanged: (value) {
                  _storageBox.put(StorageDefs.fieldInterfaceEnginePort, value);
                },
              ),
            ),
          ],
        ),
        const Divider(
          color: Colors.white24,
        ),
        Row(
          children: [
            const Text(
              "System Code",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const Spacer(),
            SizedBox(
              width: 200,
              height: 40,
              child: TextField(
                maxLength: 4,
                controller: _systemCodeController,
                readOnly: false,
                keyboardType: TextInputType.number,
                textAlignVertical: TextAlignVertical.center,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  counterText: "",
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
                onChanged: (value) {
                  _storageBox.put(StorageDefs.fieldSystemCode, value);
                },
              ),
            ),
          ],
        ),

        // const Divider(
        //   color: Colors.white24,
        // ),
        // Row(
        //   children: [
        //     const Text(
        //       "Backup Machine Config On Cloud    ",
        //       style: TextStyle(color: Colors.white70, fontSize: 14),
        //     ),
        //     const Spacer(),
        //     Expanded(
        //       child: ElevatedButton(
        //         style: LisStyles.submitButtonStyleGreen,
        //         child: const Text(
        //           'BACKUP',
        //           style: TextStyle(color: LisColor.colorWhite),
        //         ),
        //         onPressed: () {
        //           Navigator.of(context).pop();
        //         },
        //       ),
        //     ),
        //   ],
        // ),
        // const SizedBox(
        //   height: 10,
        // ),
        // Row(
        //   children: [
        //     const Text(
        //       "Restore Machine Config From Cloud",
        //       style: TextStyle(color: Colors.white70, fontSize: 14),
        //     ),
        //     const Spacer(),
        //     Expanded(
        //       child: ElevatedButton(
        //         style: LisStyles.cancelButtonStyle,
        //         child: const Text(
        //           'RESTORE',
        //           style: TextStyle(color: LisColor.colorWhite),
        //         ),
        //         onPressed: () {
        //           Navigator.of(context).pop();
        //         },
        //       ),
        //     ),
        //   ],
        // ),

        const SizedBox(
          height: 60,
        ),

        Align(
          alignment: Alignment.bottomRight,
          child: ElevatedButton(
            style: LisStyles.cancelButtonStyle,
            child: const Text(
              'CLOSE',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }
}
