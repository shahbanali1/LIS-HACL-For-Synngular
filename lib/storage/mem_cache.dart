import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:lis_desktop_app/event_bus/event_interface_engine_status.dart';
import 'package:lis_desktop_app/interface_engine/requests/machine_status_update_request.dart';

class MemCache {
  static final MemCache _singleton = MemCache._internal();
  MemCache._internal();

  factory MemCache() {
    return _singleton;
  }

  final HashMap<String, String> _memStore = HashMap<String, String>();
  final HashMap<String, MachineStatusUpdateRequest> _machineStatus =
      HashMap<String, MachineStatusUpdateRequest>();

  EventInterfaceEngineStatus _interfaceEngineStatus =
      const EventInterfaceEngineStatus("Unknown");
  List<String> _serialPortNames = [];

  ValueNotifier<int> activityCounter = ValueNotifier<int>(0);

  putInCache(String key, String value) {
    _memStore.addAll({key: value});
  }

  void increaseActivityCounter() {
    activityCounter.value++;
  }

  void decreaseActivityCounter() {
    activityCounter.value--;

    if (activityCounter.value < 0) {
      activityCounter.value = 0;
    }
  }

  setInterfaceEngineStatus(EventInterfaceEngineStatus status) {
    _interfaceEngineStatus = status;
  }

  EventInterfaceEngineStatus getInterfaceEngineStatus() {
    return _interfaceEngineStatus;
  }

  void setMachineStatus(MachineStatusUpdateRequest update) {
    _machineStatus[update.machineId!] = update;
  }

  MachineStatusUpdateRequest? getMachineStatus(String machineId) {
    return _machineStatus[machineId];
  }

  String getFromCache(String key) {
    String? val = _memStore[key];

    if (val == null) {
      return "";
    }

    return val;
  }

  setSerialPortNames(List<String> ports) {
    _serialPortNames = ports;
  }

  List<String> getSerialPortNames() {
    return _serialPortNames;
  }
}
