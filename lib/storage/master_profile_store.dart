import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_profile.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class MasterProfileStore {
  static final MasterProfileStore _singleton = MasterProfileStore._internal();
  final Box<MasterProfile> _storage =
      Hive.box<MasterProfile>(StorageDefs.masterProfileStore);

  factory MasterProfileStore() {
    return _singleton;
  }

  MasterProfileStore._internal();

  Box<MasterProfile> getBox() {
    return _storage;
  }

  MasterProfile findByCrmProfileId(int crmProfileId) {
    return _storage.values.firstWhere(
      (element) => element.crmProfileId == crmProfileId,
      orElse: () => MasterProfile(crmProfileId: -1),
    );
  }

  Future<void> clearAll() async {
    await _storage.clear(); // assuming _storage.clear() returns Future
  }

  void addProfile(MasterProfile masterProfile) {
    _storage.put(masterProfile.masterProfileId, masterProfile);
  }

  List<MasterProfile> getAll() {
    return _storage.values.toList();
  }

  void removeProfile(String masterProfileId) {
    _storage.delete(masterProfileId);
  }
}
