import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/screen_route_name.dart';
import 'package:lis_desktop_app/interface_engine/engine_process.dart';
import 'package:lis_desktop_app/interface_engine/interface_engine_router.dart';
import 'package:lis_desktop_app/models/dashboard_data.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';
import 'package:lis_desktop_app/models/master_comments.dart';
import 'package:lis_desktop_app/models/master_interpretation.dart';
import 'package:lis_desktop_app/models/master_profile.dart';
import 'package:lis_desktop_app/models/master_test_department.dart';
import 'package:lis_desktop_app/models/patient.dart';
import 'package:lis_desktop_app/models/sample_test_list.dart';
import 'package:lis_desktop_app/models/system_test.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/console_screen.dart';
import 'package:lis_desktop_app/screens/login/login_screen.dart';
import 'package:lis_desktop_app/screens/machines/machines_main_screen.dart';
import 'package:lis_desktop_app/screens/reports/report_type.dart';
import 'package:lis_desktop_app/screens/settings/settings_entry.dart';
import 'package:lis_desktop_app/screens/tests_list_screen_v3.dart';
import 'package:lis_desktop_app/screens/worklist/update_available_popup.dart';
import 'package:lis_desktop_app/screens/worklist/worklist_screen_v2.dart';
import 'package:lis_desktop_app/storage/department_test_store.dart';
import 'package:lis_desktop_app/storage/lab_machine_storage.dart';
import 'package:lis_desktop_app/storage/log_store.dart';
import 'package:lis_desktop_app/storage/machine_master_store.dart';
import 'package:lis_desktop_app/storage/master_comment_store.dart';
import 'package:lis_desktop_app/storage/master_interpretation_store.dart';
import 'package:lis_desktop_app/storage/master_profile_store.dart';
import 'package:lis_desktop_app/storage/master_test_store.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/sample_test_store.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';
import 'package:lis_desktop_app/storage/system_test_store.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/widgets/icon_radio/icon_radio.dart';
import 'package:lis_desktop_app/widgets/icon_radio/radio_model.dart';
import 'package:lis_desktop_app/widgets/status_indicator.dart';
import 'package:lis_desktop_app/widgets/three_arched_circle.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'package:shelf_plus/shelf_plus.dart' as shelf;
//import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<RadioModel> menuItems = [];
  List<Widget> screenItems = [];

  Widget? currentScreen;
  final Box appSettingsStorageBox = Hive.box(StorageDefs.appSettings);
  DashBoardData dashBoardData = DashBoardData();
  Timer? timer;

  int fromDate = 0;
  int toDate = 0;
  String appVersion = "";

  int interfaceEngineStatus = 0; // -1 error/stopped, 0 starting, 1 running
  final ValueNotifier<double> _syncPercentage = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    _initPackageInfo();

    // timer = Timer.periodic(const Duration(minutes: 15),
    //     (Timer t) => syncBookings(fromDate, toDate));

    // Listen particular event
    // EB().eventBus.on<EventBookingDateChange>().listen((e) {
    //   /*do something*/
    //   fromDate = e.bookingFromDate;
    //   toDate = e.bookingTodate;
    //   syncBookings(e.bookingFromDate, e.bookingTodate);
    // });

    if (kIsWeb) {
      LogStore().logBox.clear();
    }
    //Hide for now as per vinod sir
    // if (!kIsWeb) {
    //   menuItems.add(
    //     RadioModel(true, Icons.dashboard, text: "dash"),
    //   );

    //   screenItems.add(DashboardMainScreen(
    //     dashBoardData: dashBoardData,
    //   ));
    // }

    menuItems.add(RadioModel(true, Icons.work, text: "worksheet"));
    screenItems.add(const WorkListScreenV2());

    menuItems.add(
      RadioModel(false, Icons.monitor_heart, text: "patients"),
    );
    screenItems.add(const TestListScreenV3());

    if (!kIsWeb) {
      menuItems.add(
        RadioModel(false, Icons.dns, text: "analysers"),
      );
      screenItems.add(const MachinesMainScreen());
    }

    if (SharedPreferenceData().getRoleCode() == LisConstants.admin ||
        SharedPreferenceData().getRoleCode() == LisConstants.doctor) {
      menuItems.add(
        RadioModel(false, Icons.list, text: "reports"),
      );
      screenItems.add(const ReportTypeScreen());
    }

    // if (SharedPreferenceData().getRoleCode() == LisConstants.admin) {
    //   menuItems.add(
    //     RadioModel(false, Icons.verified_user, text: "users"),
    //   );
    //   screenItems.add(const LTUsersList());
    // }

    if (SharedPreferenceData().getRoleCode() == LisConstants.admin) {
      menuItems.add(
        RadioModel(false, Icons.notes, text: "logs"),
      );
      screenItems.add(const ConsoleScreen());
    }

    // menuItems.add(RadioModel(false, Icons.high_quality, text: "qc"));
    // screenItems.add(const QualityCheckScreen());

    menuItems.add(
      RadioModel(false, Icons.settings, text: "config"),
    );
    screenItems.add(const SettingsEntry());

    menuItems.add(
      RadioModel(false, Icons.logout, text: "logout"),
    );

    if (!kIsWeb) {
      menuItems.add(
        RadioModel(false, Icons.close_rounded, text: "exit"),
      );
    }

    currentScreen = screenItems[0];
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        verifyToken();
      },
    );
    if (!kIsWeb) {
      checkForUpdate();
    }

    // Timer.periodic(const Duration(hours: 24), (timer) {
    //   removeOldPatients();
    // });

    // removeOldPatients();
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
              barrierDismissible: false, // Prevent dismissal on outside click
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

  // void checkForUpdate() async {
  //   String updateDescription = "";
  //   try {
  //     APIManager().getLISVersionUpdateAPI(appVersion).then((value) => {
  //           updateDescription = value.lisVersion!.updateDescription ??
  //               "An update is required to continue.",
  //           if (value.statusCode == LisDimens.successCode)
  //             {
  //               if (value.lisVersion != null &&
  //                   (value.lisVersion!.forceUpdate ?? false))
  //                 {
  //                   showForceUpdateDialog(updateDescription,
  //                       isOptionalUpdate:
  //                           (value.lisVersion!.forceUpdate ?? false))
  //                 }
  //               else if (value.lisVersion != null &&
  //                   (value.lisVersion!.forceUpdate ?? false) == false &&
  //                   value.lisVersion!.updateActive == true)
  //                 {
  //                   showForceUpdateDialog(updateDescription,
  //                       isOptionalUpdate:
  //                           (value.lisVersion!.updateActive ?? false))
  //                 }
  //             }
  //         });
  //   } catch (e) {
  //     print("Error during initialization: $e");
  //   }
  // }

  // void showForceUpdateDialog(String updateDescription,
  //     {required bool isOptionalUpdate}) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: const Text("Update Required"),
  //         content: Text(updateDescription),
  //         actions: [
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop(); // Close
  //               exitApp();
  //             },
  //             child: const Text("Exit"),
  //           ),
  //           Visibility(
  //             visible: isOptionalUpdate,
  //             child: TextButton(
  //               onPressed: () {},
  //               child: const Text("Skip"),
  //             ),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop(); // Close the dialog
  //               launchUpdateUrl();
  //               //exitApp();
  //             },
  //             child: const Text("Update"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // void launchUpdateUrl() async {
  //   const updateUrl = r'https://cdn.cdn.hindustanlab.com/$/vf3s3';
  //   if (await canLaunch(updateUrl)) {
  //     await launch(updateUrl);
  //   } else {
  //     print("Could not launch update URL.");
  //   }
  // }

  Future<void> _initPackageInfo() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = info.version;
    });
  }

  void verifyToken() {
    APIManager().varifyToken().then((value) {
      if (value.statusCode == 1) {
        loadAndSyncServerData();
      } else {
        logoutUser();
      }
    }).onError((error, stackTrace) {
      logoutUser();
    }).catchError(
      (error) {
        logoutUser();
      },
    );
  }

  //Comment this because now we are saving machines in locally // 17 Nov 2023, Ali
  getAllAnalyserList() async {
    var response = await APIManager().getAllAnalysersForCenter();

    if (response.statusCode == 1 && response.machineDataList != null) {
      for (Analyser a in response.machineDataList!) {
        AnalyserStore.instance.addAnalyser(a);
      }
    }
  }

  void loadAndSyncServerData() async {
    await syncMasterTestList();

    syncMasterCommentsData();
    await syncMasterInterPretationData();
    await checkMachineRegistration();
    await syncMasterProfileData();
    await syncSampleTestList();
    await syncMasterDepartmentList();

    if (!kIsWeb) {
      await getAllAnalyserList();
      APIManager().getEquipmentList().then((value) {
        MasterMachineStore.instance
            .saveMasterMachinesList(value.equipmentList!);
      });
    }
  }

  syncMasterDepartmentList() {
    APIManager().getAllDepartments().then((value) async {
      if (value.statusCode == 1) {
        await DepartmentTestStore().clearAll();
        for (MasterTestDepartments departments
            in value.masterTestDepartments!) {
          DepartmentTestStore().addTestDepartment(departments);
        }
      }
    });
  }

  syncSampleTestList() {
    APIManager().getAllSampleTest().then((value) async {
      if (value.statusCode == 1) {
        await SampleTestStore().clearAll();
        for (SampleTestList sampleTestList in value.testSampleList!) {
          SampleTestStore().addSampleTest(sampleTestList);
        }
      }
    });
  }

  syncMasterProfileData() {
    APIManager()
        .getMasterProfileData()
        .then((value) async {
          if (value.statusCode == 1) {
            await MasterProfileStore().clearAll();
            for (MasterProfile masterProfile in value.masterProfileList!) {
              MasterProfileStore().addProfile(masterProfile);
            }
          }
        })
        .catchError((error) {})
        .onError((error, stackTrace) {});
  }

  void syncMasterCommentsData() {
    APIManager()
        .getAllMasterTestComment()
        .then((value) {
          if (value.statusCode == 1) {
            for (MasterComment masterComment in value.masterComments!) {
              MasterCommentStore().addMasterComment(masterComment);
            }
          }
        })
        .catchError((error) {})
        .onError((error, stackTrace) {});
  }

  syncMasterInterPretationData() {
    APIManager()
        .getAllMasterInterPretation()
        .then((value) async {
          if (value.statusCode == 1) {
            await MasterInterpretationStore().clearAll();
            for (MasterInterpretation interpretation
                in value.interpretations!) {
              MasterInterpretationStore().addInterpretation(interpretation);
            }
          }
        })
        .catchError((error) {})
        .onError((error, stackTrace) {});
  }

  void syncSystemTests() {
    LogStore().addLog("Syncing system tests...", "GUI");
    APIManager().getSystemTests().then((response) {
      if (response.statusCode == 1 && response.systemTestList != null) {
        for (TestForAnalyser st in response.systemTestList!) {
          TestForAnalyserStore().addSystemTest(st);
        }
        LogStore()
            .addLog("Synced ${response.systemTestList!.length} tests", "GUI");
      } else {
        LogStore().addLog(
            "Syncing system tests error: ${response.message!}", "GUI",
            type: "E");
      }
    }).onError((error, stackTrace) {
      LogStore().addLog(
          "Syncing system tests error: ${error.toString()}", "GUI",
          type: "E");
    });
  }

  @override
  dispose() {
    super.dispose();
    EngineProcess().killEngineProcess();
  }

  // Future<void> syncBookings(int fromDate, toDate) async {
  //   if (_isSyncRunning) {
  //     return;
  //   }
  //   _isSyncRunning = true;

  //   LogStore().addLog("Syncing bookings...", "GUI");
  //   int page = 0;
  //   int totalPages = 1;
  //   _syncPercentage.value = 0;
  //   while (page <= totalPages) {
  //     try {
  //       final response = await APIManager()
  //           .getBookings(fromDate, toDate, page); //then((response) {
  //       if (response.statusCode == 1 && response.patientList != null) {
  //         page = response.currentPage! + 1;
  //         totalPages = response.totalPages!;

  //         _syncPercentage.value = page / totalPages;

  //         if (response.fromDate! > 0) {
  //           SharedPreferenceData().setBookingFromDate(response.fromDate!);
  //         }
  //         if (response.toDate! > 0) {
  //           SharedPreferenceData().setBookingToDate(response.toDate!);
  //         }
  //         for (Patient p in response.patientList!) {
  //           PatientStore().addPatient(p);
  //         }

  //         LogStore().addLog(
  //             "Synced ${response.patientList!.length} booking", "GUI",
  //             stdOut: true);
  //       } else {
  //         page++;
  //         LogStore().addLog("Syncing booking error: ${response.message}", "GUI",
  //             type: "E", stdOut: true);
  //       }
  //     } on Exception catch (e) {
  //       page++;
  //       LogStore().addLog("Syncing booking error: ${e.toString()}", "GUI",
  //           type: "E", stdOut: true);
  //     }
  //   }
  //   _isSyncRunning = false;
  //   _syncPercentage.value = 0;
  // }

  checkMachineRegistration() {
    syncSystemTests();
    if (!kIsWeb) {
      startInterfaceEngineServer();
    }

    // syncBookings(0, 0);
  }

  DashBoardData performCalculation(List<Patient> patients) {
    DashBoardData dashBoardData = DashBoardData();
    dashBoardData.totalPatients = patients.length.toDouble();
    double tests = 0;
    double approvedTest = 0;
    double notPerformedTest = 0;
    double performedTest = 0;
    double analyserTests = 0;
    HashMap<String, double> machineTests = HashMap();

    // for (Patient patient in patients) {
    //   if (dashBoardData.fromDate == 0 ||
    //       dashBoardData.fromDate > patient.bookingDate!) {
    //     dashBoardData.fromDate = patient.bookingDate!;
    //   }

    //   if (dashBoardData.toDate < patient.bookingDate!) {
    //     dashBoardData.toDate = patient.bookingDate!;
    //   }

    //   if (patient.testList == null) {
    //     continue;
    //   }
    //   tests += patient.testList!.length;
    //   for (var test in patient.testList!) {
    //     var testResult =
    //         TestResultStore().findByTestInfoId(test.lisTestInformationId!);
    //     if (testResult.crmTestId != "-1") {
    //       if (testResult.analyserName != null) {
    //         analyserTests++;
    //         if (testResult.resultValue == null ||
    //             testResult.resultValue!.isEmpty) {
    //           machineTests[testResult.analyserName!] =
    //               (machineTests[testResult.analyserName!] ?? 0) + 1;
    //         }
    //       }
    //       if (testResult.isAuthorized != null && testResult.approvedByDoctor!) {
    //         approvedTest++;
    //       } else if (testResult.resultValue != null) {
    //         performedTest++;
    //       } else {
    //         notPerformedTest++;
    //       }
    //     } else {
    //       notPerformedTest++;
    //     }
    //   }
    // }
    dashBoardData.totalTests = tests;
    dashBoardData.approvedTests = approvedTest;
    dashBoardData.notPerformedTests = notPerformedTest;
    dashBoardData.performedTests = performedTest;
    dashBoardData.analyserTests = analyserTests;
    dashBoardData.analyserInfo = machineTests;

    return dashBoardData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: LisColor.backgroundColorDark,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _getMenuBar(),
            Expanded(
                child: Column(children: [
              Container(
                height: 75,
                decoration: const BoxDecoration(
                  color: Color.fromARGB(128, 33, 47, 60),
                  borderRadius: BorderRadius.all(
                    Radius.circular(8),
                  ),
                ),
                child: getStatusView(),
              ),
              currentScreen!
            ])),
          ],
        ));
  }

  Widget getPatinetsCount(int count) {
    return SizedBox(
      height: 70,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            count.toString(),
            style: const TextStyle(color: Colors.white, fontSize: 32),
          ),
          const Text(
            "Patients",
            style: TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<String> getVersionName() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e) {
      print('Error getting version name: $e');
      return 'Version not available';
    }
  }

  Widget getStatusView() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var element in getMachineWidgets(dashBoardData)) element,
        getUserInfoWidget(),
        Text(
          "Version: $appVersion",
          style: const TextStyle(color: LisColor.colorWhite),
        ),
        SizedBox(
          width: 150,
          child: Row(
            children: [
              Visibility(
                visible: !kIsWeb,
                child: Padding(
                    padding: const EdgeInsets.only(right: 18.0),
                    child: Tooltip(
                      message:
                          "LIS Interface Bridge: ${interfaceEngineStatus == 1 ? "Running" : "Not Running"}",
                      child: StatusIndicator(
                        status: interfaceEngineStatus,
                      ),
                    )),
              ),
              Visibility(
                visible: !kIsWeb,
                child: Padding(
                    padding: const EdgeInsets.only(right: 18.0),
                    child: ValueListenableBuilder(
                        valueListenable: EngineProcess().engineStatus,
                        builder: (context, value, child) {
                          return Tooltip(
                            message:
                                "Interface Engine: ${value == 1 ? "Running" : "Not Running"}",
                            child: StatusIndicator(
                              status: value,
                            ),
                          );
                        })),
              ),
              ValueListenableBuilder(
                valueListenable: MemCache().activityCounter,
                builder: (BuildContext context, int value, Widget? child) {
                  return Visibility(
                    visible: value > 0,
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Stack(children: [
                        ValueListenableBuilder(
                          valueListenable: _syncPercentage,
                          builder: (context, value, child) {
                            return Visibility(
                              visible: value > 0,
                              child: CircularProgressIndicator(
                                color: Colors.amber,
                                value: value,
                              ),
                            );
                          },
                        ),
                        const ThreeArchedCircle(
                          size: 30,
                          color: Colors.amber,
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ],
          ),
        )
      ],
    );
  }

  List<Widget> getMachineWidgets(DashBoardData data) {
    List<Widget> widgets = [];

    data.analyserInfo.forEach((key, value) {
      widgets.add(
        SizedBox(
          height: 70,
          width: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                value.toStringAsFixed(0),
                style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                key,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
        ),
      );
    });

    return widgets;
  }

  Widget getUserInfoWidget() {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: SizedBox(
        height: 70,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${SharedPreferenceData().getUserFirstName()} ${SharedPreferenceData().getUserLastName()}",
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            Text(
              "${SharedPreferenceData().getUserRole()}, ${SharedPreferenceData().getCenterName()}",
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  syncMasterTestList() async {
    var response = await APIManager().getMasterTestList();

    for (var element in response.masterTestList!) {
      MasterTestStore().addMasterTest(element);
    }
  }

  // void removeOldPatients() {
  //   var now = DateTime.now();
  //   var threeDaysAgo = now.subtract(const Duration(days: 3));

  //   for (var patient in PatientStore().getAll()) {
  //     var bookingDateInMillis = patient.bookingDate!;
  //     var bookingDate =
  //         DateTime.fromMillisecondsSinceEpoch(bookingDateInMillis);
  //     if (bookingDate.isBefore(threeDaysAgo)) {
  //       PatientStore().removePatient(patient);
  //       if (patient.testList == null) continue;
  //       for (PatientTest pt in patient.testList!) {
  //         TestResultStore().removeTestResult(pt.lisTestInformationId!);
  //       }
  //     }
  //   }
  // }

  startInterfaceEngineServer() async {
    setState(() {
      interfaceEngineStatus = 0;
    });
    LogStore().addLog("Starting engine interface...", "Engine Interface");

    String port = appSettingsStorageBox
        .get(StorageDefs.fieldInterfaceEnginePort, defaultValue: "8987");

    shelf.shelfRun(
      interfaceAppServerHandler,
      defaultEnableHotReload: false,
      defaultShared: true,
      defaultBindPort: int.parse(port),
      onStarted: (address, port) {
        MemCache().putInCache(
            StorageDefs.fieldInterfaceEngineHost, address.toString());

        setState(() {
          interfaceEngineStatus = 1;
        });
        LogStore().addLog("started engine interface", "Engine Interface");
        startEngineProcess();
      },
      onStartFailed: (e) {
        MemCache()
            .putInCache(StorageDefs.fieldInterfaceEngineHost, "localhost");
        interfaceEngineStatus = -1;
        setState(() {
          interfaceEngineStatus = -1;
        });
        LogStore().addLog(
            "Error starting engine interface... $e", "Engine Interface",
            type: "E");
      },
    );
  }

  startEngineProcess() {
    EngineProcess().startEngineProcess();
    // LogStore().addLog("Starting engine process...", "Engine Process");

    // var process = Process.start("/usr/local/bin/python3",
    //     ["/Users/vinod/Projects/lis/serial_python/main.py"],
    //     workingDirectory: "/Users/vinod/Projects/lis/serial_python");

    // process.then((p) {
    //   LogStore()
    //       .addLog("Engine process started. PID: ${p.pid}", "Engine Process");
    //   MemCache().putInCache("pid", p.pid.toString());

    //   p.stdout.listen((event) {
    //     LogStore().addLog("Data received: $event", "Engine Process");
    //   });
    // });
  }

  Widget _getMenuBar() {
    return Padding(
      padding: const EdgeInsets.all(9.0),
      child: Container(
        width: 80,
        decoration: const BoxDecoration(
          color: LisColor.backgroundColorLight,
          borderRadius: BorderRadius.all(
            Radius.circular(32),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 28.0),
          child: ListView.builder(
              itemCount: menuItems.length,
              itemBuilder: (BuildContext context, int index) {
                return InkWell(
                  splashColor: Colors.lightBlueAccent,
                  onTap: () {
                    setState(() {
                      for (var element in menuItems) {
                        element.isSelected = false;
                      }
                      menuItems[index].isSelected = true;

                      if (menuItems[index].text == "logout") {
                        Commonfunctions.instance.confirmationDialogYesNo(
                            context, LisString.messageLogout, () {
                          logoutUser();
                        }, null);
                      } else if (menuItems[index].text == "exit") {
                        exitApp();
                      } else {
                        if (menuItems[index].text == "analysers") {
                          String sysyemCode = appSettingsStorageBox.get(
                              StorageDefs.fieldSystemCode,
                              defaultValue: "");

                          if (sysyemCode == "system_code" ||
                              sysyemCode.isEmpty) {
                            // Commonfunctions.instance.showSnackBar(context,
                            //     "System Code is not set, please set system code or contanct admin.");
                            Commonfunctions.instance.showDialogOk(context,
                                "System Code is not set, please set system code or contanct admin.");
                          } else {
                            currentScreen = screenItems[index];
                          }
                        } else {
                          currentScreen = screenItems[index];
                        }
                      }
                    });
                  },
                  child: IconRadioButton(menuItems[index]),
                );
              }),
        ),
      ),
    );
  }

  void exitApp() {
    EngineProcess().killEngineProcess();
    if (kIsWeb) {
      _deleteCacheDir();
      _deleteAppDir();
    }
    exit(0);
  }

  void logoutUser() {
    Commonfunctions.instance
        .showSnackBar(context, "Losgin session expired. Please login again");

    SharedPreferenceData().setUserToken("");
    SharedPreferenceData().setUserID("");
    SharedPreferenceData().setUserRole("");
    SharedPreferenceData().setUserGroup("");
    SharedPreferenceData().setUserGroupId("");
    SharedPreferenceData().setCenterId("");
    SharedPreferenceData().setRoleCode(0);
    SharedPreferenceData().setBookingFromDate(0);
    SharedPreferenceData().setBookingToDate(0);
    SharedPreferenceData().setDepartment("");

    SharedPreferenceData().setLoggedIn(false);

    if (kIsWeb) {
      _deleteCacheDir();
      _deleteAppDir();
    }

    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (BuildContext context) => const LoginScreen()),
        ModalRoute.withName(ScreenRouteName
            .loginScreenRoute) // Replace this with your root screen's route name (usually '/')
        );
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
}
