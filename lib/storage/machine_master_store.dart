import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/models/equipment_model.dart';

class MasterMachineStore {
  MasterMachineStore._privateConstructor();
  static final MasterMachineStore instance =
      MasterMachineStore._privateConstructor();

  final Box<MasterEquipment> _masterMachineBox =
      Hive.box<MasterEquipment>("master_machines");

  void saveMasterMachinesList(List<MasterEquipment> machines) {
    removeAll();
    _masterMachineBox.addAll(machines);
    _masterMachineBox.flush();
  }

  Box<MasterEquipment> getBox() {
    return _masterMachineBox;
  }

  void removeAll() {
    try {
      _masterMachineBox.deleteAll(_masterMachineBox.keys);
    } catch (e) {}
  }

  List<MasterEquipment> getAllMasterMachines() {
    return _masterMachineBox.values.toList();
  }
}
