import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/master_interpretation.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class MasterInterpretationStore {
  static final MasterInterpretationStore _singleton =
      MasterInterpretationStore._internal();
  final Box<MasterInterpretation> _storage =
      Hive.box<MasterInterpretation>(StorageDefs.masterInterpretationStore);

  factory MasterInterpretationStore() {
    return _singleton;
  }

  MasterInterpretationStore._internal();

  Box<MasterInterpretation> getBox() {
    return _storage;
  }

  void addInterpretation(MasterInterpretation interpretations) {
    _storage.put(interpretations.interpretationId, interpretations);
  }

  List<MasterInterpretation> getAllInterpretation() {
    return _storage.values.toList();
  }

  Future<void> clearAll() async {
    await _storage.clear(); // assuming _storage.clear() returns Future
  }

  void removeInterpretation(String interpretationId) {
    _storage.delete(interpretationId);
  }

  MasterInterpretation findByCrmId(int crmTestId) {
    return _storage.values.firstWhere(
        (element) => element.crmTestId == crmTestId,
        orElse: () => MasterInterpretation(crmTestId: -1));
  }
}
