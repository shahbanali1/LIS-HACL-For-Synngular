import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/screens/settings/lab_technician_list.dart';
import 'package:lis_desktop_app/screens/settings/master_comments_list.dart';
import 'package:lis_desktop_app/screens/settings/master_interpretation_screen.dart';
import 'package:lis_desktop_app/screens/settings/master_profile_screen.dart';
import 'package:lis_desktop_app/screens/settings/master_tests_list.dart';
import 'package:lis_desktop_app/screens/settings/settings_main_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';

class SettingsEntry extends StatefulWidget {
  const SettingsEntry({super.key});

  @override
  State<SettingsEntry> createState() => _SettingsEntryState();
}

class _SettingsEntryState extends State<SettingsEntry> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18.0, bottom: 18, right: 18),
      child: Container(
          alignment: Alignment.topCenter,
          height: UIHelper.getInnerScreenHeight(context),
          decoration: const BoxDecoration(
            color: Color.fromARGB(128, 33, 47, 60),
            borderRadius: BorderRadius.all(
              Radius.circular(32),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: SingleChildScrollView(child: _buildScreen())),
          )),
    );
  }

  Widget _buildScreen() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: getWidgets(),
    );
  }

  List<Widget> getWidgets() {
    List<Widget> widgets = [];
    if (SharedPreferenceData().getRoleCode() == LisConstants.admin && !kIsWeb) {
      widgets.add(_getConfigWidget(
          configTitle: "Application Settings",
          iconData: Icons.settings_applications_rounded,
          whichConfigScreen: const SettingsMainScreen()));
    }

    widgets.add(_getConfigWidget(
        configTitle: "Master Tests List",
        iconData: Icons.list_alt,
        whichConfigScreen: const MasterTestListScreen()));
    widgets.add(_getConfigWidget(
        configTitle: "Profiles",
        iconData: Icons.account_tree,
        whichConfigScreen: const MasterProfileScreen()));
    widgets.add(_getConfigWidget(
        configTitle: "Comments",
        iconData: Icons.comment,
        whichConfigScreen: const MasterCommentsListScreen()));
    widgets.add(_getConfigWidget(
        configTitle: "interpretation",
        iconData: Icons.interpreter_mode,
        whichConfigScreen: const MasterInterpretationScreen()));
    if (SharedPreferenceData().getRoleCode() == LisConstants.admin && !kIsWeb) {
      widgets.add(_getConfigWidget(
          configTitle: "Lab Technician Users",
          iconData: Icons.group,
          whichConfigScreen: const LabTechnicianListScreen()));
    }
    return widgets;
  }

  Widget _getConfigWidget(
      {required String configTitle,
      required IconData iconData,
      required Widget whichConfigScreen}) {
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
                    child: whichConfigScreen,
                  ));
        },
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                iconData,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(
                height: 15,
              ),
              Text(
                configTitle,
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
