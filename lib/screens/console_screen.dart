import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/storage/log_store.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';

class ConsoleScreen extends StatefulWidget {
  const ConsoleScreen({super.key});

  @override
  State<ConsoleScreen> createState() => _ConsoleScreenState();
}

class _ConsoleScreenState extends State<ConsoleScreen> {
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
    return ValueListenableBuilder(
        valueListenable: LogStore().logBox.listenable(),
        builder: (context, box, widget) {
          return ListView.builder(
              shrinkWrap: true,
              reverse: false,
              itemCount: box.length,
              itemBuilder: (context, index) {
                String logData = box.getAt(index);
                return SelectableText(
                  logData,
                  style: TextStyle(
                      color: LisColor.getColorForType(logData.characters.first),
                      fontSize: 14),
                );
              });
        });
  }
}
