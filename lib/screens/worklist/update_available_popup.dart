import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/interface_engine/engine_process.dart';
import 'package:lis_desktop_app/models/version_update_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateAvailablePopup extends StatefulWidget {
  final VersionUpdateModel versionUpdateModel;
  final bool isOptionalUpdate;
  const UpdateAvailablePopup({
    super.key,
    required this.versionUpdateModel,
    required this.isOptionalUpdate,
  });

  @override
  State<UpdateAvailablePopup> createState() => _UpdateAvailablePopupState();
}

class _UpdateAvailablePopupState extends State<UpdateAvailablePopup> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            popupCloseWidget(),
            const Divider(
              color: Colors.white12,
            ),
            const SizedBox(height: 10),

            // Text(
            //   " lldfj ;lksfals dlfas fassfa a;slfaslk  a;fa a;dfa af a;l;a  akfj asjf akja;d a alkf lkadf afdak adfa a;lfa ;asf a;lkdf askf aka alkdffj ada k fa ravi nadi slfk sldj  dakadkladsk aldkdk asladklkfalla ass s s sdd ssd s sd  s d s d ds d s d d  sd ali ali alid dlkfjd  adsfdkassd ss s s s",
            //   style:
            //       const TextStyle(color: LisColor.colorWhite, fontSize: 16),
            //   maxLines: 2, // Limits the text to 3 lines
            //   overflow:
            //       TextOverflow.ellipsis, // Adds "..." if the text overflows
            // ),

            Text(
              widget.versionUpdateModel.updateType.toString(),
              style:
                  const TextStyle(color: LisColor.warningColor, fontSize: 15),
              maxLines: 3, // Limits the text to 3 lines
              overflow:
                  TextOverflow.ellipsis, // Adds "..." if the text overflows
            ),
            const SizedBox(height: 10),
            Expanded(
                child: SingleChildScrollView(
                    child: Text(
              widget.versionUpdateModel.updateDescription.toString(),
              style: const TextStyle(color: LisColor.colorWhite),
            ))),
            const SizedBox(height: 20),
            buttonContainerView(),
          ],
        ),
      ),
    );
  }

  Widget popupCloseWidget() {
    return Center(
        // child: Text(
        //   "LIS New Update Available Your Version: ${widget.versionUpdateModel.userVersion} Available Version: ${widget.versionUpdateModel.currentVersion}",
        //   style: const TextStyle(color: LisColor.colorWhite, fontSize: 16),
        // ),
        child: RichText(
      text: TextSpan(
        style: const TextStyle(color: LisColor.colorWhite, fontSize: 16),
        children: [
          const TextSpan(text: "LIS New Update Available Your Version: "),
          TextSpan(
            text: "${widget.versionUpdateModel.userVersion} ",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const TextSpan(text: "Available Version: "),
          TextSpan(
            text: widget.versionUpdateModel.currentVersion,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ));
  }

  Widget buttonContainerView() {
    return Column(
      children: [
        Align(
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 30,
                width: 120,
                child: ElevatedButton(
                  style: LisStyles.cancelButtonStyle,
                  child: const Text(
                    'EXIT',
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(); // Close
                    exitApp();
                  },
                ),
              ),
              const SizedBox(
                width: 20,
              ),
              Visibility(
                visible: widget.isOptionalUpdate,
                child: SizedBox(
                  height: 30,
                  width: 120,
                  child: ElevatedButton(
                    style: LisStyles.submitButtonStyle,
                    child: const Text(
                      "SKIP",
                      style: TextStyle(color: LisColor.colorWhite),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close
                    },
                  ),
                ),
              ),
              const SizedBox(
                width: 20,
              ),
              SizedBox(
                height: 30,
                width: 120,
                child: ElevatedButton(
                  style: LisStyles.submitButtonStyleGreen,
                  child: const Text(
                    "UPDATE",
                    style: TextStyle(color: LisColor.colorWhite),
                  ),
                  onPressed: () {
                    launchUpdateUrl();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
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
}
