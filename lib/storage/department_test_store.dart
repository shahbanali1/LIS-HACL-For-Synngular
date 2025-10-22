import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_test_department.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class DepartmentTestStore {
  static final DepartmentTestStore _singleton = DepartmentTestStore._internal();
  final Box<MasterTestDepartments> _storage =
      Hive.box<MasterTestDepartments>(StorageDefs.departmentStore);

  factory DepartmentTestStore() {
    return _singleton;
  }
  DepartmentTestStore._internal();

  Box<MasterTestDepartments> getBox() {
    return _storage;
  }

  void addTestDepartment(MasterTestDepartments departments) {
    _storage.put(departments.masterTestDepartmentId, departments);
  }

  Future<void> clearAll() async {
    await _storage.clear(); // assuming _storage.clear() returns Future
  }

  List<MasterTestDepartments> getAllTestDepartment() {
    return _storage.values.toList();
  }

  void removeTestDepartment(String sampleTestId) {
    _storage.delete(sampleTestId);
  }
}
