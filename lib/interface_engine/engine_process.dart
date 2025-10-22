import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:lis_desktop_app/storage/log_store.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';

class EngineProcess {
  static final EngineProcess _singleton = EngineProcess._internal();

  factory EngineProcess() {
    return _singleton;
  }

  EngineProcess._internal();

  final ValueNotifier<int> engineStatus = ValueNotifier<int>(0);
  int? _processId;
  void startEngineProcess() {
    var enginePath = Platform.environment["LIS_ENGINE_PATH"];

    if (enginePath == null) {
      var dir = Platform.resolvedExecutable;
      File file = File(dir);
      enginePath = "${file.parent.path}\\LISEngine.exe";
    }

    if (File(enginePath).existsSync()) {
      Process.start(enginePath, []).then((value) {
        _processId = value.pid;
        engineStatus.value = 1;
        value.stdout.pipe(stdout);
        value.stderr.pipe(stderr);
      }).catchError((err) {
        engineStatus.value = -1;
      });
    } else {
      LogStore().addLog(
          "Unable to start Interface Engine. Engine not found.", "Engine",
          type: "E");
    }
  }

  void killEngineProcess() {
    if (kIsWeb) {
      return;
    }
    try {
      LogStore().addLog(
          "Killing engine with PID: $_processId", "Engine Process",
          type: "W");
      Process.killPid(_processId!);
    } catch (e) {
      LogStore().addLog("Killing engine error", "Engine Process", type: "E");
    }
  }
}
