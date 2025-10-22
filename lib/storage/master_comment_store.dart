import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_comments.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class MasterCommentStore {
  static final MasterCommentStore _singleton = MasterCommentStore._internal();
  final Box<MasterComment> _storage =
      Hive.box<MasterComment>(StorageDefs.masterCommentList);

  factory MasterCommentStore() {
    return _singleton;
  }

  MasterCommentStore._internal();

  Box<MasterComment> getBox() {
    return _storage;
  }

  void addMasterComment(MasterComment masterComments) {
    _storage.put(masterComments.masterCommentId, masterComments);
  }

  MasterComment findByMasterCommentId(int crmTestId) {
    return _storage.values.firstWhere(
        (element) => element.crmTestId == crmTestId,
        orElse: () => MasterComment(masterCommentId: "-1"));
  }

  List<MasterComment> findAllByMasterCommentId(int crmTestId) {
    return _storage.values
        .where((element) => element.crmTestId == crmTestId)
        .toList();
  }

  List<MasterComment> getAll() {
    return _storage.values.toList();
  }

  void removeComment(String masterCommentId) {
    _storage.delete(masterCommentId);
  }
}
