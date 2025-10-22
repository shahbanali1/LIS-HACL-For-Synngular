import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/equipment_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';

class AddQualityControlScreen extends StatefulWidget {
  const AddQualityControlScreen({super.key});

  @override
  State<AddQualityControlScreen> createState() =>
      _AddQualityControlScreenState();
}

class _AddQualityControlScreenState extends State<AddQualityControlScreen> {
  String fromDate = "Select Date";
  DateTime? fromDateLong;
  MasterEquipment? selectedMasterMachine;
  EquipmentModel? equipmentModel;
  late Future<EquipmentModel> futureEquipmentModel;
  List<MasterEquipment>? equipmentList;
  TextEditingController descriptionController = TextEditingController();
  bool isLoaderVisible = false;
  List<String> selectedFiles = [];
  List<FilePickerResult?> selectedAttachmentFiles = [];

  @override
  void initState() {
    super.initState();
    getCurrentDate();
    getAnalyserList();
  }

  getAnalyserList() {
    //    APIManager().getEquipmentList().then((value) {
    //   if (value.statusCode == 1) {
    //     equipmentList = value.equipmentList!;
    //   }
    // });
    futureEquipmentModel = APIManager().getEquipmentList();
  }

  void getCurrentDate() {
    DateTime today = DateTime.now();

    fromDate = "${today.day} - ${today.month} - ${today.year} ";
    final fromDateWithoutTime = DateTime(today.year, today.month, today.day);
    fromDateLong = fromDateWithoutTime;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Container(
            height: UIHelper.getInnerScreenHeight(context),
            decoration: const BoxDecoration(
              color: Color.fromARGB(128, 33, 47, 60),
              borderRadius: BorderRadius.all(
                Radius.circular(9),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: getAddQcWidget(),
            )),
      ),
    );
  }

  Widget getAddQcWidget() {
    return Column(
      children: [
        Row(
          children: [
            const Text(
              "Add Quality Control",
              style: TextStyle(color: Colors.white),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(
                Icons.close,
                color: LisColor.colorRed,
              ),
            ),
          ],
        ),
        const Divider(
          height: .1,
          color: Colors.white30,
        ),
        const SizedBox(
          height: 20,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Date",
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                const SizedBox(
                  height: 4,
                ),
                SizedBox(
                  width: 165,
                  height: 32,
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.calendar_month,
                      color: Colors.white,
                    ),
                    label: Text(fromDate),
                    onPressed: () {
                      showDatePicker(
                        context: context,
                        initialDate: fromDateLong ?? DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                        useRootNavigator: false,
                      ).then((date) {
                        if (date != null) {
                          final fromDateWithoutTime =
                              DateTime(date.year, date.month, date.day);
                          fromDate =
                              "${date.day} - ${date.month} - ${date.year}";

                          fromDateLong = fromDateWithoutTime;
                          setState(() {});
                        }
                      });
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(LisColor
                          .backgroundColorDark), // Set your desired background color here
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              width: 10,
            ),
            FutureBuilder(
                future: futureEquipmentModel,
                builder: ((context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          LisColor.secondaryColor),
                    ));
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text('analyser not fount: ${snapshot.error}'));
                  } else {
                    final data = snapshot.data;
                    equipmentModel = data;
                    selectedMasterMachine = data!.equipmentList![0];
                    return getMachineList(data);
                  }
                })),
            const SizedBox(
              width: 10,
            ),
            attachmentWidget(),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 100,
          width: 500, // Set a fixed height for the horizontal ListView
          child: ListView.builder(
            scrollDirection:
                Axis.horizontal, // Set the scroll direction to horizontal
            itemCount: selectedAttachmentFiles.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  width: 60,
                  height:
                      60, // Set a fixed width for each item in the horizontal ListView
                  child: ListTile(
                    leading: const Icon(
                      Icons.image,
                      color: Colors.white,
                      size: 40,
                    ), // You can customize the icon based on file type
                    // trailing: IconButton(
                    //   icon: const Icon(
                    //     Icons.remove,
                    //     color: Colors.white,
                    //   ),
                    //   onPressed: () {
                    //     // Remove the file at the specified index
                    //     setState(() {
                    //       selectedAttachmentFiles.removeAt(index);
                    //     });
                    //   },
                    // ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        // widgetSelectedFile(),
        const SizedBox(
          height: 10,
        ),
        getDescriptionWidget(),
        const SizedBox(
          height: 10,
        ),
        getActionButton(),
      ],
    );
  }

  Widget widgetSelectedFile() {
    return ListView.builder(
      itemCount: selectedFiles.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(selectedFiles[index]),
        );
      },
    );
  }

  getActionButton() {
    return SizedBox(
      width: 500,
      height: 50,
      child: Column(
        children: [
          Visibility(
            visible: !isLoaderVisible,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 40,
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
                  width: 50,
                ),
                SizedBox(
                  width: 200,
                  height: 40,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      'SAVE',
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      addQCValidation();
                    },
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

  void addQCValidation() {
    if (fromDateLong == null) {
      Commonfunctions.instance.showDialogOk(
          context, "Date should not be empty, please select date");
    } else if (selectedMasterMachine == null) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select analyser from dropdown");
    } else if (descriptionController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter description");
    } else {
      Commonfunctions.instance.confirmationDialogYesNo(
          context, "Are you sure? you want to add QC with given details.", () {
        addQualityControlAPICall();
      }, null);
    }
  }

  addQualityControlAPICall() {
    APIManager()
        .addQualithyControlAPI(
            selectedMasterMachine!.equipmentId.toString(),
            fromDateLong!.millisecondsSinceEpoch,
            selectedFiles,
            descriptionController.text)
        .then((value) {
      setState(() {
        isLoaderVisible = false;
      });

      if (value.statusCode == 1) {
        Navigator.pop(context);
      } else {
        showOkDialog(context,
            "Unable to add new QC. Please try again. Contact system administrator if the issue persist");
      }
    }).catchError((_) {
      setState(() {
        isLoaderVisible = false;
      });
      showOkDialog(context,
          "Unable to add new QC. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) {
      setState(() {
        isLoaderVisible = false;
      });
      showOkDialog(context,
          "Unable to add new QC. Please try again. Contact system administrator if the issue persist.\n\n$error");
    });
  }

  getDescriptionWidget() {
    return SizedBox(
      width: 500,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Description",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(
            height: 5,
          ),
          TextField(
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            controller: descriptionController,
            keyboardType: TextInputType.text,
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

  Widget attachmentWidget() {
    return GestureDetector(
      onTap: () async {
        // bool hasPermission = await _checkPermission();
        // if (hasPermission) {
        //   _pickFiles();
        // } else {
        //   _showPermissionDialog();
        // }
        getFileFromSystem();
      },
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: const Icon(
          Icons.attachment,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget getMachineList(EquipmentModel equipmentModel) {
    return SizedBox(
      height: LisDimens.dropDownButtonHeight,
      width: 250,
      child: DropdownButtonFormField<MasterEquipment>(
        decoration: LisStyles.dropDownButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items: equipmentModel.equipmentList
            ?.map<DropdownMenuItem<MasterEquipment>>((MasterEquipment value) {
          return DropdownMenuItem<MasterEquipment>(
            value: value,
            child: Text(
              value.equipmentName!,
              style: LisStyles.dropDownButtonMenuItemsTextStyle,
            ),
          );
        }).toList(),
        onChanged: (MasterEquipment? value) {
          //setState(() {
          selectedMasterMachine = value;
          //});
        },
      ),
    );
  }

  void getFileFromSystem() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf', 'png', 'jpeg'],
    );

    if (result != null) {
      setState(() {
        selectedAttachmentFiles.add(result);
      });
    } else {
      // User canceled the picker
      print("User canceled the picker");
    }
  }

  // Future<bool> _checkPermission() async {
  //   var status = await Permission.storage.status;
  //   if (status.isGranted) {
  //     return true;
  //   } else {
  //     var result = await Permission.storage.request();
  //     if (result.isGranted) {
  //       return true;
  //     } else {
  //       return false;
  //     }
  //   }
  // }

  // void _showPermissionDialog() {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: const Text('Permission Required'),
  //         content:
  //             const Text('Please grant storage permission to upload files.'),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop();
  //             },
  //             child: const Text('OK'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // void _pickFiles() async {
  //   FilePickerResult? result = await FilePicker.platform.pickFiles(
  //     allowMultiple: true,
  //     type: FileType.custom,
  //     allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
  //   );

  //   if (result != null) {
  //     List<String> filePaths = result.paths.map((path) => path!).toList();
  //     setState(() {
  //       selectedFiles = filePaths;
  //     });
  //   }
  // }
}
