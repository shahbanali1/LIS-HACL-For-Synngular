import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/booking_details_response.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class TestAndResultStore {
  static final TestAndResultStore _instance = TestAndResultStore._internal();

  factory TestAndResultStore() {
    return _instance;
  }

  TestAndResultStore._internal();

  final Box<TestAndResult> _storage =
      Hive.box<TestAndResult>(StorageDefs.testAndResultStore);

  void add(TestAndResult tr) {
    tr.result!.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
    _storage.put(tr.result!.testInfoId, tr);
  }

  Box<TestAndResult> getBox() {
    return _storage;
  }

  TestAndResult findByTestInfoId(String testInfoId) {
    return _storage.values.firstWhere(
        (element) => element.result!.testInfoId == testInfoId, orElse: () {
      return TestAndResult();
    });
  }

  void remove(String testInfoId) {
    _storage.delete(testInfoId);
  }
}
