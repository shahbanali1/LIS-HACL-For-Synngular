import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/system_test.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class TestForAnalyserStore {
  static final TestForAnalyserStore _singleton =
      TestForAnalyserStore._internal();
  final Box<TestForAnalyser> _storage =
      Hive.box<TestForAnalyser>(StorageDefs.systemTestList);

  factory TestForAnalyserStore() {
    return _singleton;
  }

  TestForAnalyserStore._internal();

  Box<TestForAnalyser> getBox() {
    return _storage;
  }

  void addSystemTest(TestForAnalyser systemTest) {
    _storage.put(systemTest.lisLabTestId, systemTest);
  }

  void removeSystemTest(String lisMachineTestId) {
    _storage.delete(lisMachineTestId);
  }

  List<TestForAnalyser> getAll() {
    return _storage.values.toList();
  }

  TestForAnalyser? findOneByCrmTestId(String crmTestId) {
    var list = _storage.values
        .where((element) => element.crmTestId == crmTestId)
        .toList();

    if (list.isEmpty) {
      return null;
    }

    return list.first;
  }

  List<TestForAnalyser> findByCrmTestId(String crmTestId) {
    return _storage.values
        .where((element) => element.crmTestId == crmTestId)
        .toList();
  }

  List<TestForAnalyser> findByMachineTestId(String machineTestId) {
    return _storage.values
        .where((element) => element.machineTestId == machineTestId)
        .toList();
  }

  List<TestForAnalyser> findByMachineTestIdAndMachineId(
      String machineTestId, String machineId) {
    machineTestId = machineTestId.replaceAll("\\x", "");
    machineTestId = machineTestId.trim();
    return _storage.values
        .where((element) =>
            machineTestId.toLowerCase() ==
                element.machineTestId!.toLowerCase() &&
            element.machineId == machineId)
        .toList();
  }

  List<TestForAnalyser> findByCrmTestIdAndMachineId(
      String crmTestId, String machineId) {
    return _storage.values
        .where((element) =>
            element.crmTestId!.toLowerCase() == crmTestId.toLowerCase() &&
            element.machineId == machineId)
        .toList();
  }

//New method added for testing will remove once testing is done
  List<TestForAnalyser> findByCrmTestIdAndMachineIdandMachineTestId(
      String crmTestId, String machineTestId, String machineId) {
    machineTestId = machineTestId.replaceAll("\\x", "");
    machineTestId = machineTestId.trim();
    return _storage.values
        .where((element) =>
            element.crmTestId!.toLowerCase() == crmTestId.toLowerCase() &&
            element.machineId == machineId &&
            machineTestId.toLowerCase() == element.machineTestId!.toLowerCase())
        .toList();
  }

  List<TestForAnalyser> findByMachineId(String machineId) {
    return _storage.values
        .where((element) => element.machineId == machineId)
        .toList();
  }
}
