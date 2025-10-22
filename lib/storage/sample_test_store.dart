import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/sample_test_list.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class SampleTestStore {
  static final SampleTestStore _singleton = SampleTestStore._internal();
  final Box<SampleTestList> _storage =
      Hive.box<SampleTestList>(StorageDefs.sampleTestStore);

  factory SampleTestStore() {
    return _singleton;
  }
  SampleTestStore._internal();

  Box<SampleTestList> getBox() {
    return _storage;
  }

  void addSampleTest(SampleTestList testSample) {
    _storage.put(testSample.sampleTestId, testSample);
  }

  Future<void> clearAll() async {
    await _storage.clear(); // assuming _storage.clear() returns Future
  }

  List<SampleTestList> getAllSampleTest() {
    return _storage.values.toList();
  }

  void removeSampleTest(String sampleTestId) {
    _storage.delete(sampleTestId);
  }
}
