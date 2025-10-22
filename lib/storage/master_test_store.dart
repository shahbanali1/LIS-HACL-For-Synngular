import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_test_model.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class MasterTestStore {
  static final MasterTestStore _singleton = MasterTestStore._internal();
  final Box<MasterTest> _storage =
      Hive.box<MasterTest>(StorageDefs.masterTestList);

  factory MasterTestStore() {
    return _singleton;
  }

  MasterTestStore._internal();

  Box<MasterTest> getBox() {
    return _storage;
  }

  void clearAll() {
    _storage.clear();
  }

  void addMasterTest(MasterTest masterTest) {
    _storage.put(masterTest.masterTestId, masterTest);
  }

  List<MasterTest> getAll() {
    return _storage.values.toList();
  }

  List<String> getAllTestNames() {
    return _storage.values.map((e) => e.testName!).toList();
  }

  MasterTest findByCrmTestId(String crmTestId) {
    return _storage.values.firstWhere(
        (element) => element.crmTestId == crmTestId,
        orElse: () => MasterTest(crmTestId: "-1"));
  }
}
