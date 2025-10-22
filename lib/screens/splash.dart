import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/interface_engine/engine_process.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/models/equipment_model.dart';
import 'package:lis_desktop_app/models/igra_models/igra_bulk_test_authentication_model.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';
import 'package:lis_desktop_app/models/master_comments.dart';
import 'package:lis_desktop_app/models/master_interpretation.dart';
import 'package:lis_desktop_app/models/master_profile.dart';
import 'package:lis_desktop_app/models/master_test_department.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/models/sample_test_list.dart';
import 'package:lis_desktop_app/models/system_test.dart';
import 'package:lis_desktop_app/models/version_update_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/home_screen.dart';
import 'package:lis_desktop_app/screens/login/login_screen.dart';
import 'package:lis_desktop_app/storage/adapters/igra_test_and_result_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/lab_machine_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/machine_master_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/master_comment_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/master_interpretation_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/master_profile_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/master_test_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/sample_test_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/system_test_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/test_and_result_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/test_department_adapter.dart';
import 'package:lis_desktop_app/storage/adapters/test_reult_adapter.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  bool isLoggedIn = false;

  Future<void> initHiveBoxes() async {
    String? suppDir;

    if (!kIsWeb) {
      // var dir = await getApplicationSupportDirectory();/
      var dir = Platform.resolvedExecutable;
      File file = File(dir);
      dir = "${file.parent.path}\\data\\";
      suppDir = dir;
    }

    await Hive.initFlutter(suppDir);

    Hive.registerAdapter(MachineMasterAdapter());
    Hive.registerAdapter(AnalyserAdapter());
    Hive.registerAdapter(SystemTestAdapter());
    Hive.registerAdapter(TestResultAdapter());

    Hive.registerAdapter(MasterTestAdapter());
    Hive.registerAdapter(MasterCommentAdapter());
    Hive.registerAdapter(MasterInterpretationAdapter());
    Hive.registerAdapter(MasterProfileAdapter());
    Hive.registerAdapter(SampleTestAdapter());
    Hive.registerAdapter(DepartmentTestAdapter());
    Hive.registerAdapter(TestAndResultAdapter());
    Hive.registerAdapter(IgraTestAndResultAdapter());

    await Hive.openBox<MasterEquipment>(StorageDefs.machineMasterList);
    await Hive.openBox(StorageDefs.appSettings);
    await Hive.openBox<Analyser>(StorageDefs.machinesList);
    await Hive.openBox<String>("logs");
    await Hive.openBox<TestForAnalyser>(StorageDefs.systemTestList);
    // await Hive.openBox<TestResult>(StorageDefs.testResultStore);
    // await Hive.openBox<Patient>(StorageDefs.patientStore);

    await Hive.openBox<MasterTest>(StorageDefs.masterTestList);
    await Hive.openBox<MasterComment>(StorageDefs.masterCommentList);
    await Hive.openBox<MasterInterpretation>(
        StorageDefs.masterInterpretationStore);
    await Hive.openBox<MasterProfile>(StorageDefs.masterProfileStore);
    await Hive.openBox<SampleTestList>(StorageDefs.sampleTestStore);
    await Hive.openBox<MasterTestDepartments>(StorageDefs.departmentStore);
    await Hive.openBox<TestAndResult>(StorageDefs.testAndResultStore);
    await Hive.openBox<GetBulkTests>(StorageDefs.igraTestAndResultStore);

    if (!kIsWeb) {
      var src = Platform.environment["LIS_BE_URL"];
      if (src != null && src.trim().isNotEmpty) {
        APIManager().setBaseUrl(src);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      var logger =
          Logger(printer: PrettyPrinter(printTime: true), output: FileOutput());
      WidgetsFlutterBinding
          .ensureInitialized(); //imp line need to be added first
      FlutterError.onError = (FlutterErrorDetails details) {
        logger.e(details.exception);
        logger.e(details.stack);

        print("Error :  ${details.exception}");
        print("StackTrace :  ${details.stack}");
      };
    }

    //initSplashFlow();

    initHiveBoxes().then(
      (value) {
        checkUserLoggedInOrNot();

        Timer(
          const Duration(seconds: 5),
          () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => isLoggedIn == false
                  ? const LoginScreen()
                  : const HomeScreen(),
            ),
          ),
        );
      },
    );
  }

  // Future<void> initSplashFlow() async {
  //   try {
  //     await initHiveBoxes();

  //     // Wait for the update check
  //     //bool forceUpdateRequired = await checkForUpdate();

  //     VersionUpdateModel versionUpdate =
  //         await APIManager().getLISVersionUpdateAPI("1.0.6");

  //     if (versionUpdate.statusCode == LisDimens.successCode) {
  //       String updateDescription =
  //           versionUpdate.lisVersion!.updateDescription ??
  //               "An update is required to continue.";
  //       if (versionUpdate.lisVersion != null &&
  //           (versionUpdate.lisVersion!.forceUpdate ?? false)) {
  //         showForceUpdateDialog(updateDescription,
  //             isOptionalUpdate:
  //                 (versionUpdate.lisVersion!.forceUpdate ?? false));
  //       } else if (versionUpdate.lisVersion != null &&
  //           (versionUpdate.lisVersion!.forceUpdate ?? false) == false &&
  //           versionUpdate.lisVersion!.updateActive == true) {
  //         showForceUpdateDialog(updateDescription,
  //             isOptionalUpdate:
  //                 (versionUpdate.lisVersion!.updateActive ?? false));
  //       }
  //     } else {
  //       checkUserLoggedInOrNot();

  //       Timer(
  //         const Duration(seconds: 5),
  //         () => Navigator.of(context).pushReplacement(
  //           MaterialPageRoute(
  //             builder: (context) => isLoggedIn == false
  //                 ? const LoginScreen()
  //                 : const HomeScreen(),
  //           ),
  //         ),
  //       );
  //     }

  //     // if (versionUpdate.lisVersion != null &&
  //     //     versionUpdate.lisVersion!.forceUpdate == true) {
  //     //   String updateDescription =
  //     //       versionUpdate.lisVersion!.updateDescription ??
  //     //           "An update is required to continue.";
  //     //   showForceUpdateDialog(updateDescription);
  //     // }

  //     // if (!forceUpdateRequired) {
  //     //   checkUserLoggedInOrNot();

  //     //   Timer(
  //     //     const Duration(seconds: 5),
  //     //     () => Navigator.of(context).pushReplacement(
  //     //       MaterialPageRoute(
  //     //         builder: (context) => isLoggedIn == false
  //     //             ? const LoginScreen()
  //     //             : const HomeScreen(),
  //     //       ),
  //     //     ),
  //     //   );
  //     // }
  //   } catch (e) {
  //     print("Error during initialization: $e");
  //   }
  // }

  // Future<bool> checkForUpdate() async {
  //   try {
  //     VersionUpdateModel versionUpdate =
  //         await APIManager().getLISVersionUpdateAPI("1.0.6");

  //     if (versionUpdate.lisVersion != null &&
  //         versionUpdate.lisVersion!.forceUpdate == true) {
  //       String updateDescription =
  //           versionUpdate.lisVersion!.updateDescription ??
  //               "An update is required to continue.";
  //       showForceUpdateDialog(updateDescription);
  //       return true; // Force update required
  //     }
  //   } catch (e) {
  //     print("Error while checking for update: $e");
  //   }
  //   return false; // No force update required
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
  //               onPressed: () {
  //                 Navigator.of(context).pop(); // Close
  //                 checkUserLoggedInOrNot();
  //                 Timer(
  //                   const Duration(seconds: 5),
  //                   () => Navigator.of(context).pushReplacement(
  //                     MaterialPageRoute(
  //                       builder: (context) => isLoggedIn == false
  //                           ? const LoginScreen()
  //                           : const HomeScreen(),
  //                     ),
  //                   ),
  //                 );
  //               },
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

  checkUserLoggedInOrNot() {
    SharedPreferenceData prefs = SharedPreferenceData();
    isLoggedIn = prefs.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Image.asset(
              "assets/hacl_logo.png",
              height: 104,
              width: 460,
            ),
          ),
          Align(
              alignment: FractionalOffset.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Powered by",
                      style: TextStyle(
                          color: LisColor.textColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Image.asset(
                      "assets/adventics_logo.png",
                      height: 30,
                      width: 120,
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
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

class FileOutput extends LogOutput {
  late File file;

  FileOutput() {
    var dir = Platform.resolvedExecutable;
    File f = File(dir);
    dir = "${f.parent.path}\\data";
    file = File("$dir\\applog.log");
  }

  @override
  void output(OutputEvent event) async {
    for (var line in event.lines) {
      await file.writeAsString("${line.toString()}\n",
          mode: FileMode.writeOnlyAppend);
    }
  }
}
