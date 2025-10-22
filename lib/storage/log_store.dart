import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LogStore {
  static final LogStore _singleton = LogStore._internal();
  final Box logBox = Hive.box<String>("logs");
  int _logSize = 999;

  factory LogStore() {
    return _singleton;
  }

  LogStore._internal();

  void addLog(String log, String head,
      {String type = "I", bool stdOut = false}) {
    if (kIsWeb) {
      _logSize = 10;
    }
    String logData =
        "${type.toUpperCase()} ${head.toUpperCase().padRight(20)} [${_todayDate()}] $log";

    if (logBox.length > _logSize) {
      logBox.deleteAt(0);
    }

    if (stdOut) {
      print(logData);
    }

    logBox.add(logData);
  }

  String _todayDate() {
    DateTime now = DateTime.now();

    return "${now.year.toString()}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}-${now.minute.toString().padLeft(2, '0')}-${now.second.toString().padLeft(2, '0')}";
  }
}
