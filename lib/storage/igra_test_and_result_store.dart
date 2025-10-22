import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/igra_models/igra_bulk_test_authentication_model.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class IgraTestAndResultStore {
  static final IgraTestAndResultStore _instance =
      IgraTestAndResultStore._internal();

  factory IgraTestAndResultStore() {
    return _instance;
  }

  IgraTestAndResultStore._internal();

  final Box<GetBulkTests> _storage =
      Hive.box<GetBulkTests>(StorageDefs.igraTestAndResultStore);

  void add(GetBulkTests tr) {
    tr.result!.resultModifyDate = DateTime.now().millisecondsSinceEpoch;
    _storage.put(tr.result!.testInfoId, tr);
  }

  Box<GetBulkTests> getBox() {
    return _storage;
  }

  GetBulkTests findByTestInfoId(String testInfoId) {
    return _storage.values.firstWhere(
        (element) => element.result!.testInfoId == testInfoId, orElse: () {
      return GetBulkTests();
    });
  }

  void remove(String testInfoId) {
    _storage.delete(testInfoId);
  }
}
