import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/interface_engine/engine_process.dart';
import 'package:lis_desktop_app/models/center_name_model.dart';
import 'package:lis_desktop_app/models/dashboard_count_response.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/reports/summary_report_screen.dart';
import 'package:lis_desktop_app/screens/tests_list_screen_v3.dart';
import 'package:lis_desktop_app/screens/worklist/dashboard_patient_list_widget.dart';
import 'package:lis_desktop_app/screens/worklist/dashboard_test_list_widget.dart';
import 'package:lis_desktop_app/screens/worklist/patient_count_list_widget.dart';
import 'package:lis_desktop_app/screens/worklist/update_available_popup.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:toggle_switch/toggle_switch.dart';
import 'package:url_launcher/url_launcher.dart';

class WorkListScreenV2 extends StatefulWidget {
  const WorkListScreenV2({super.key});

  @override
  State<WorkListScreenV2> createState() => _WorkListScreenStateV2();
}

class _WorkListScreenStateV2 extends State<WorkListScreenV2>
    with SingleTickerProviderStateMixin {
  String fromDate = "Select From Date";
  String toDate = "Select To Date";
  DateTime? fromDateLong;
  DateTime? toDateLong;
  final SharedPreferenceData _sharedPreferenceData = SharedPreferenceData();
  final TextEditingController _searchTextController = TextEditingController();
  // bool isSearchFromBarcode = false;

  int initialTabIndex = 0;
  int userType = 0;

  String selectedCenterName = "All Center";
  String selectedPatientType = "Authentication Pending";
  late Future<CenterNameModel> getCenterNameList;
  bool _isLoading = false;
  String appVersion = "";

  @override
  void initState() {
    userType = _sharedPreferenceData
        .getRoleCode(); //1=Admin, 2=Doctor, 3=Lab Technition
    super.initState();
    //initPackageInfo();
    getTodayFromDate();
    getTodayToDate();
    getCenterName();
    //checkForUpdate();
  }

  void getCenterName() {
    getCenterNameList = APIManager().getCenterNameListAPI();
  }

  void getTodayFromDate() {
    DateTime today = DateTime.now();

    fromDate = "${today.day} - ${today.month} - ${today.year} ";
    final fromDateWithoutTime = DateTime(today.year, today.month, today.day);
    fromDateLong = fromDateWithoutTime;
  }

  void getTodayToDate() {
    DateTime today = DateTime.now();

    toDate = "${today.day} - ${today.month} - ${today.year}";
    final toDateWithoutTime =
        DateTime(today.year, today.month, today.day, 23, 59, 59);
    toDateLong = toDateWithoutTime;
  }

  void checkForUpdate() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    try {
      APIManager().getLISVersionUpdateAPI(info.version).then((value) {
        //APIManager().getLISVersionUpdateAPI("1.0.5").then((value) {
        if (value.statusCode == LisDimens.successCode) {
          if (value.forceUpdate == true) {
            showDialog(
              context: context,
              barrierDismissible: false, // Prevent dismissal on outside click
              builder: (context) => FractionallySizedBox(
                  widthFactor: .6,
                  heightFactor: 0.7,
                  child: Dialog(
                    child: UpdateAvailablePopup(
                      versionUpdateModel: value,
                      isOptionalUpdate: false,
                    ),
                  )),
            );

            // showForceUpdateDialog(value.updateDescription.toString(),
            //     isOptionalUpdate: false);
          } else if (value.forceUpdate == false && value.updateActive == true) {
            // showForceUpdateDialog(value.updateDescription.toString(),
            //     isOptionalUpdate: true);
            showDialog(
              context: context,
              builder: (context) => FractionallySizedBox(
                  widthFactor: .6,
                  heightFactor: 0.7, // 50% of the screen height
                  child: Dialog(
                    child: UpdateAvailablePopup(
                      versionUpdateModel: value,
                      isOptionalUpdate: true,
                    ),
                  )),
            );
          }
        }
      });
    } catch (e) {
      print("Error during initialization: $e");
    }
  }

  void showForceUpdateDialog(String updateDescription,
      {required bool isOptionalUpdate}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("LIS New Update Available"),
          content: SingleChildScrollView(child: Text(updateDescription)),
          actions: [
            // TextButton(
            //   onPressed: () {
            //     Navigator.of(context).pop(); // Close
            //     exitApp();
            //   },
            //   child: const Text("Exit"),
            // ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close
                exitApp();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, // Set the background color
                foregroundColor: Colors.white, // Set the text color
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8), // Rounded corners
                ),
              ),
              child: const Text("Exit"),
            ),
            Visibility(
              visible: isOptionalUpdate,
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close
                },
                child: const Text("Skip"),
              ),
            ),
            TextButton(
              onPressed: () {
                //Navigator.of(context).pop(); // Close the dialog
                launchUpdateUrl();
                //exitApp();
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  void launchUpdateUrl() async {
    const updateUrl = r'https://cdn.cdn.hindustanlab.com/$/vf3s3';
    if (await canLaunch(updateUrl)) {
      await launch(updateUrl);
    } else {
      print("Could not launch update URL.");
    }
  }

  void exitApp() {
    EngineProcess().killEngineProcess();
    if (kIsWeb) {
      _deleteCacheDir();
      _deleteAppDir();
    }
    exit(0);
  }

  /// this will delete cache
  Future<void> _deleteCacheDir() async {
    try {
      final cacheDir = await getTemporaryDirectory();

      if (cacheDir.existsSync()) {
        cacheDir.deleteSync(recursive: true);
      }
    } on Exception catch (e) {
      print(e);
    }
  }

  /// this will delete app's storage
  Future<void> _deleteAppDir() async {
    try {
      final appDir = await getApplicationSupportDirectory();

      if (appDir.existsSync()) {
        appDir.deleteSync(recursive: true);
      }
    } on Exception catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 9.0, bottom: 3, right: 9),
      child: Container(
          alignment: Alignment.topCenter,
          height: UIHelper.getInnerScreenHeight(context),
          decoration: const BoxDecoration(
            color: Color.fromARGB(128, 33, 47, 60),
            borderRadius: BorderRadius.all(
              Radius.circular(9),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                filterAndRefresh(),
                const SizedBox(height: 10),
                _buildScreen(),
              ],
            ),
          )),
    );
  }

  Widget _buildScreen() {
    int type = _sharedPreferenceData
        .getRoleCode(); //1=Admin, 2=Doctor, 3=Lab Technition
    userType = type;
    if (type == 3) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _getCountWidget("opd", "OPD"),
              _getCountWidget(
                "ipd",
                "IPD",
              ),
              _getCountWidget("Emergency", "EMERGENCY"),
              _getCountWidget("Total Tests", "Total Tests"),
              _getCountWidget("Tests Pending", "Results Due Save"),
              _getCountWidget("Total Patients", "Total Patients"),
              _getCountWidget(
                "Patients Pending",
                "Patients Result",
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          const Divider(),
          Row(
            children: [
              ToggleSwitch(
                radiusStyle: true,
                cornerRadius: 10,
                minHeight: 40,
                totalSwitches: 2,
                borderWidth: 1,
                borderColor: const [
                  LisColor.backgroundColorDark,
                ],
                initialLabelIndex: initialTabIndex,
                minWidth: 170,
                labels: const ["TESTS LIST", "PATIENTS LIST"],
                activeBgColor: const [
                  LisColor.backgroundColorDark,
                ],
                inactiveBgColor: LisColor.backgroundColorLight,
                activeFgColor: LisColor.infoColor,
                inactiveFgColor: LisColor.colorWhite,
                onToggle: (index) => {changeType(index!)},
              ),
              const Spacer(),
              Visibility(
                visible: SharedPreferenceData().getRoleCode() == 1 ||
                    SharedPreferenceData().getRoleCode() == 2,
                child: ElevatedButton.icon(
                  style: LisStyles.submitButtonStyleGreen,
                  onPressed: () {
                    Commonfunctions.instance.confirmationDialogYesNo(context,
                        "Are you sure? you want to bulk authenticate selected range From: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(fromDateLong!.millisecondsSinceEpoch)} To: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(toDateLong!.millisecondsSinceEpoch)} date.",
                        () {
                      bulkAuthontication(context);
                    }, null);
                  },
                  icon: const Icon(
                    Icons.check,
                    color: LisColor.colorWhite,
                    size: 16,
                  ), // Add your desired icon here
                  label: const Text(
                    "Bulk Authontication",
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
          getDataTable()
        ],
      );
    } else {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _getCountWidget("opd", "OPD"),
              _getCountWidget("ipd", "IPD"),
              _getCountWidget("Emergency", "EMERGENCY"),
              _getCountWidget("Tests Pending", "Test Pending at LT"),
              _getCountWidget("Total Tests", "Tests Performed"),
              _getCountWidget(
                  "Not Authorized Tests", "Results Due Authorization"),

              _getCountWidget("Total Patients", "Total Patients"),
              _getCountWidget(
                  "Not Authorized Patients", "Patients Due Authorization"),

              //Need to uncomment once API will deploy
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          const Divider(),
          Row(
            children: [
              ToggleSwitch(
                radiusStyle: true,
                cornerRadius: 10,
                minHeight: 40,
                totalSwitches: 2,
                borderWidth: 1,
                borderColor: const [
                  LisColor.backgroundColorDark,
                ],
                initialLabelIndex: initialTabIndex,
                minWidth: 170,
                labels: const ["TESTS LIST", "PATIENTS LIST"],
                activeBgColor: const [
                  LisColor.backgroundColorDark,
                ],
                inactiveBgColor: LisColor.backgroundColorLight,
                activeFgColor: LisColor.infoColor,
                inactiveFgColor: LisColor.colorWhite,
                onToggle: (index) => {changeType(index!)},
              ),
              const SizedBox(
                width: 10,
              ),
              Visibility(
                  visible: initialTabIndex == 1,
                  child: getPatientTypeDropDown()),
              const Spacer(),
              Row(
                children: [
                  Visibility(
                    visible: SharedPreferenceData().getRoleCode() == 1 ||
                        SharedPreferenceData().getRoleCode() == 2,
                    child: Stack(
                      children: [
                        ElevatedButton.icon(
                          style: LisStyles.submitButtonStyleGreen,
                          onPressed: () {
                            Commonfunctions.instance.confirmationDialogYesNo(
                                context,
                                "Are you sure? you want to bulk authenticate selected range From: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(fromDateLong!.millisecondsSinceEpoch)} To: ${Commonfunctions.instance.getFormatedDateFromTimestampDDMMYYYY(toDateLong!.millisecondsSinceEpoch)} date.",
                                () {
                              bulkAuthontication(context);
                            }, null);
                          },
                          icon: const Icon(
                            Icons.check,
                            color: LisColor.colorWhite,
                            size: 16,
                          ),
                          label: const Text(
                            "Bulk Authentication",
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                        if (_isLoading)
                          Container(
                            color: Colors.black.withOpacity(
                                0.5), // Semi-transparent background
                            child: const Center(
                              child: CircularProgressIndicator(), // Loader
                            ),
                          ),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: initialTabIndex == 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: ElevatedButton.icon(
                        style: LisStyles.submitButtonStyleGreen,
                        onPressed: () {
                          showDialog(
                              context: context,
                              builder: (context) => const Dialog(
                                    child: TestListScreenV3(),
                                  ));
                        },
                        icon: const Icon(
                          Icons.people,
                          color: LisColor.colorWhite,
                          size: 16,
                        ), // Add your desired icon here
                        label: const Text(
                          "Show All Patients",
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
          getDataTable()
        ],
      );
    }
  }

  void bulkAuthontication(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        // Return a Dialog widget with a CircularProgressIndicator
        return const Dialog(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(), // Progress indicator
                SizedBox(height: 20),
                Text(
                  "Authenticating...", // Text to indicate process
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      //await Future.delayed(const Duration(seconds: 5));
      await APIManager()
          .bulkTestAuthonticationAPI(
        fromDateLong!.millisecondsSinceEpoch,
        toDateLong!.millisecondsSinceEpoch,
        selectedCenterName,
      )
          .then((value) {
        if (value.statusCode == 1) {
          Navigator.of(context).pop();
          Commonfunctions.instance.showDialogOk(
            context,
            "Selected date range provisionally authenticated successfully",
          );
        } else {
          Navigator.of(context).pop();
          Commonfunctions.instance.showDialogOk(
            context,
            "Unable to authenticate Selected date range",
          );
        }
      });

      // If the API call is successful, show success message
      // ignore: use_build_context_synchronously
    } catch (error) {
      // If there's an error, show error message
      // ignore: use_build_context_synchronously
      Navigator.of(context).pop();
      // ignore: use_build_context_synchronously
      Commonfunctions.instance.showDialogOk(
        context,
        "Unable to authenticate Selected date range",
      );
    }
  }

  Function? exportButtonClicked() {
    return () {};
  }

  Widget _getCountWidget(String key, String label) {
    return InkWell(
      onTap: () {
        showDialog(
            context: context,
            builder: (context) => Dialog(
                  child: PatientCountListWidget(
                    barcode: _searchTextController.text.trim(),
                    centerName: selectedCenterName,
                    paramName: key,
                    fromDate: fromDateLong!.millisecondsSinceEpoch,
                    toDate: toDateLong!.millisecondsSinceEpoch,
                    lableName: label,
                  ),
                )).then((value) {
          setState(() {});
        });
      },
      child: SizedBox(
        height: 70,
        width: 100,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FutureBuilder(
              future: APIManager().getTestCountForKey(
                  key,
                  fromDateLong!.millisecondsSinceEpoch,
                  toDateLong!.millisecondsSinceEpoch,
                  selectedCenterName),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SpinKitPulse(
                    color: Colors.white,
                    size: 32,
                  );
                }

                if (snapshot.hasData) {
                  DashboardCountResponse countResponse = snapshot.data!;

                  countResponse.value ??= 0;

                  return Text(
                    countResponse.value.toString(),
                    style: TextStyle(
                      color: label == "EMERGENCY" ? Colors.red : Colors.amber,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                } else if (snapshot.hasError) {
                  return const Text(
                    "---",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }

                return const SpinKitPulse(
                  color: Colors.white,
                  size: 32,
                );
              },
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: label == "EMERGENCY" ? Colors.red : Colors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int getResultPatients(int totalPatient, int patientPending) {
    return totalPatient - patientPending;
  }

  void changeType(int index) {
    initialTabIndex = index;

    setState(() {});
  }

  Widget getDataTable() {
    switch (initialTabIndex) {
      case 0:
        return SizedBox(
          height: MediaQuery.of(context).size.height * .51,
          width: MediaQuery.of(context).size.width * .90,
          child: DashboardTestListWidget(
            userType: _sharedPreferenceData.getRoleCode(),
            fromDate: fromDateLong!.millisecondsSinceEpoch,
            toDate: toDateLong!.millisecondsSinceEpoch,
            centerName: selectedCenterName == "All Center"
                ? selectedCenterName = ""
                : selectedCenterName,
            barcode: _searchTextController.text.trim(),
            onExportClick: exportButtonClicked,
          ),
        );
      case 1:
        return SizedBox(
          height: MediaQuery.of(context).size.height * .51,
          width: MediaQuery.of(context).size.width * .90,
          child: DashboardPatientListWidget(
            userType: _sharedPreferenceData.getRoleCode(),
            fromDate: fromDateLong!.millisecondsSinceEpoch,
            toDate: toDateLong!.millisecondsSinceEpoch,
            centerName: selectedCenterName == "All Center"
                ? selectedCenterName = ""
                : selectedCenterName,
            barcode: _searchTextController.text.trim(),
            patientType: selectedPatientType,
          ),
        );
    }
    return const Text("Loading...");
  }

  void showMessage() {
    Commonfunctions.instance.showDialogOk(
        context, "Worksheet Exported successfully, Please check downloads");
  }

  String concatenateStrings(List<String> stringArray) {
    return stringArray.join(', ');
  }

  Widget filterAndRefresh() {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: LisColor.backgroundColorLight,
        borderRadius: BorderRadius.all(
          Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "From Date",
                  style: TextStyle(color: LisColor.colorWhite),
                ),
                const SizedBox(
                  height: 4,
                ),
                SizedBox(
                  width: 160,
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
                        // if (date != null) {
                        //   final fromDateWithoutTime =
                        //       DateTime(date.year, date.month, date.day);

                        //   if (toDateLong != null &&
                        //           toDateLong!.isAfter(fromDateWithoutTime) ||
                        //       toDateLong!
                        //           .isAtSameMomentAs(fromDateWithoutTime)) {
                        //     fromDate =
                        //         "${date.day} - ${date.month} - ${date.year}";

                        //     fromDateLong = fromDateWithoutTime;
                        //     setState(() {});
                        //   } else {
                        //     Commonfunctions.instance.showDialogOk(context,
                        //         "From date should be before or equal to toDate");
                        //   }
                        // }
                        if (date != null) {
                          final fromDateWithoutTime =
                              DateTime(date.year, date.month, date.day);

                          if (toDateLong != null &&
                                  toDateLong!.isAfter(fromDateWithoutTime) ||
                              toDateLong!
                                  .isAtSameMomentAs(fromDateWithoutTime)) {
                            // Calculate the difference in days
                            final differenceInDays = toDateLong!
                                .difference(fromDateWithoutTime)
                                .inDays;

                            // Check if the difference is within 31 days
                            if (differenceInDays <= 31) {
                              fromDate =
                                  "${date.day} - ${date.month} - ${date.year}";
                              fromDateLong = fromDateWithoutTime;
                              setState(() {});
                            } else {
                              Commonfunctions.instance.showDialogOk(context,
                                  "Date Range Difference should not be more than 31 days");
                            }
                          } else {
                            Commonfunctions.instance.showDialogOk(context,
                                "From date should be before or equal to toDate");
                          }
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
              width: 16,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("To Date",
                    style: TextStyle(color: LisColor.colorWhite)),
                const SizedBox(
                  height: 4,
                ),
                SizedBox(
                  width: 160,
                  height: 32,
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.calendar_month,
                      color: Colors.white,
                    ),
                    label: Text(toDate),
                    onPressed: () {
                      showDatePicker(
                              context: context,
                              initialDate: toDateLong ?? DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now())
                          .then((date) {
                        if (date != null) {
                          final toDateWithoutTime = DateTime(
                              date.year, date.month, date.day, 23, 59, 59);

                          if (fromDateLong != null &&
                                  fromDateLong!.isBefore(toDateWithoutTime) ||
                              fromDateLong!
                                  .isAtSameMomentAs(toDateWithoutTime)) {
                            // Calculate the difference in days
                            final differenceInDays = toDateWithoutTime
                                .difference(fromDateLong!)
                                .inDays;

                            if (differenceInDays <= 31) {
                              toDate =
                                  "${date.day} - ${date.month} - ${date.year}";
                              toDateLong = toDateWithoutTime;
                              setState(() {});
                            } else {
                              Commonfunctions.instance.showDialogOk(context,
                                  "Date range Difference should not be more than 31 days");
                            }
                          } else {
                            Commonfunctions.instance.showDialogOk(context,
                                "To date should be After or equal to FromDate");
                          }
                          // final toDateWithoutTime = DateTime(
                          //     date.year, date.month, date.day, 23, 59, 59);

                          // if (fromDateLong != null &&
                          //         fromDateLong!.isBefore(toDateWithoutTime) ||
                          //     fromDateLong!
                          //         .isAtSameMomentAs(toDateWithoutTime)) {
                          //   toDate =
                          //       "${date.day} - ${date.month} - ${date.year}";

                          //   toDateLong = toDateWithoutTime;
                          //   setState(() {});
                          // } else {
                          //   Commonfunctions.instance.showDialogOk(context,
                          //       "To date should be After or equal to FromDate");
                          // }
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
              width: 16,
            ),
            workSheetFilterByDesk(),
            const SizedBox(width: 16),
            searchBarcode(),
            const Spacer(),
            Visibility(
              visible: SharedPreferenceData().getRoleCode() ==
                      LisConstants.labTechnician &&
                  SharedPreferenceData().getUserType() == 1,
              child: SizedBox(
                height: 35,
                child: ElevatedButton(
                  style: LisStyles.selectedButtonStyle,
                  child: const Text(
                    'Upload Report',
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    _selectFile();
                  },
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Visibility(
              visible: false,
              child: SizedBox(
                height: 35,
                child: ElevatedButton(
                  style: LisStyles.selectedButtonStyle,
                  child: const Text(
                    'Refresh',
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    callWorkListApi(fromDateLong!.millisecondsSinceEpoch,
                        toDateLong!.millisecondsSinceEpoch);
                  },
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Visibility(
              visible: userType == 1 || userType == 2,
              child: SizedBox(
                height: 35,
                child: ElevatedButton(
                  style: LisStyles.selectedButtonStyle,
                  child: const Text(
                    'Summary Report',
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    showDialog(
                        context: context,
                        builder: (context) => const Dialog(
                              child: ReportScreen(),
                            )).then((value) {
                      setState(() {});
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null) {
      File? selectedFile = File(result.files.single.path!);

      // ignore: use_build_context_synchronously
      Commonfunctions.instance.confirmationDialogYesNo(
          context, "Are you sure you want to upload selected csv file", () {
        uploadAttachment(selectedFile);
      }, null);
    } else {
      // User canceled the picker
    }
  }

  void uploadAttachment(File filePath) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent user from dismissing the dialog
      builder: (BuildContext context) {
        return const Dialog(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text('Uploading...'),
              ],
            ),
          ),
        );
      },
    );

    APIManager().uploadCSVFile(filePath).then((value) {
      Navigator.pop(context); // Dismiss the dialog when the upload is complete
      if (value.statusCode == 1) {
        Commonfunctions.instance.showDialogOk(context,
            "CSV File uploaded successfully. \n\n Successfully Uploaded Barcodes \n\n ${value.saveResultSampleId} \n\n Not Uploaded Barcodes \n\n  ${value.failedSampleId} \n\n Already Saved Barcodes \n\n  ${value.saveResultSampleId}");
      } else {
        Commonfunctions.instance.showDialogOk(
            context, "Unable to upload CSV file, Please fill data manually");
      }
    }).catchError((error) {
      Navigator.pop(context); // Dismiss the dialog in case of error
      print("Error uploading file: $error");
      // Handle error here, if needed
    });
  }

  Widget workSheetFilterByDesk() {
    return FutureBuilder(
        future: getCenterNameList,
        builder: ((context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Expanded(
              child: Center(
                  child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(LisColor.secondaryColor),
              )),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Center not found: ${snapshot.error}'));
          } else {
            final data = snapshot.data;
            //if (data != null && data.centerName!.isNotEmpty) {
            return getCenterWidget(data!.centerName!.toSet());
            //}
          }
        }));
  }

  Widget getPatientTypeDropDown() {
    return SizedBox(
      width: 250,
      height: 35,
      child: DropdownButtonFormField<String>(
        value: selectedPatientType,
        decoration: LisStyles.dropDownWhiteButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items: Commonfunctions.instance.getPatientTypeList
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
            selectedPatientType = value!;
          });
        },
      ),
    );
  }

  Widget getCenterWidget(Set<String> centerName) {
    centerName.add("All Center");
    return SizedBox(
      width: 180,
      height: 35,
      child: DropdownButtonFormField<String>(
        value: "All Center",
        decoration: LisStyles.dropDownWhiteButtonDecoration,
        style: LisStyles.dropDownButtonTextStyle,
        iconEnabledColor: Colors.white,
        isExpanded: true,
        dropdownColor: LisColor.backgroundColorDark,
        items: centerName.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value.toString(),
              style: LisStyles.dropDownButtonMenuItemsTextStyle,
            ),
          );
        }).toList(),
        onChanged: (String? value) {
          setState(() {
            if (value == "All Center") {
              selectedCenterName = "All Center";
            } else {
              selectedCenterName = value!;
            }
          });
        },
      ),
    );
  }

  callWorkListApi(int fromDate, int toDate) {
    setState(() {});
  }

  Widget searchBarcode() {
    return Row(
      children: [
        SizedBox(
          width: 230,
          height: 35,
          child: TextField(
            onChanged: (value) {},
            maxLength: 10,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly
            ],
            controller: _searchTextController,
            textAlignVertical: TextAlignVertical.center,
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              prefixIcon: const Icon(
                Icons.search,
                color: Colors.white60,
              ),
              suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _searchTextController.clear();
                      //isSearchFromBarcode = false;
                    });
                  },
                  icon: const Icon(
                    Icons.clear,
                    color: Colors.white60,
                  )),
              hintText: "Search by barcode",
              hintStyle: const TextStyle(color: Colors.white60),
              enabledBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
                borderSide: BorderSide(
                  color: Colors.white60,
                ),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                borderSide: BorderSide(
                  color: Colors.blueAccent,
                ),
              ),
              counterText: "",
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        SizedBox(
          height: 35,
          child: ElevatedButton(
            style: LisStyles.selectedButtonStyle,
            child: const Text(
              'Search',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              if (_searchTextController.text.isEmpty) {
                Commonfunctions.instance
                    .showDialogOk(context, "Please enter barcode");
              } else if (_searchTextController.text.isNotEmpty &&
                  _searchTextController.text.length < 10) {
                Commonfunctions.instance.showDialogOk(
                    context, "Please enter 10 digit valid barcode");
              } else {
                setState(() {});
              }
            },
          ),
        ),
      ],
    );
  }
}
