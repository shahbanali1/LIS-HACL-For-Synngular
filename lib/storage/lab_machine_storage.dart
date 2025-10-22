import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class AnalyserStore {
  AnalyserStore._privateConstructor();
  static final AnalyserStore instance = AnalyserStore._privateConstructor();

  final Box<Analyser> _storageBox =
      Hive.box<Analyser>(StorageDefs.machinesList);

  getListenable() {
    return _storageBox.listenable();
  }

  void addAnalyser(Analyser analyser) {
    _storageBox.put(analyser.machineId, analyser);
  }

  List<Analyser> getAllAnalysers() {
    return _storageBox.values.toList();
  }

  Analyser findByMachineId(String? machineId) {
    if (machineId == null) {
      return Analyser(machineId: "-1");
    }

    return _storageBox.values.firstWhere(
        (element) => element.machineId == machineId,
        orElse: () => Analyser(machineId: "-1"));
  }

  void deleteAnalyser(String analyserId) {
    _storageBox.delete(analyserId);
  }
}
