
class EquipmentModel {
  List<MasterEquipment>? equipmentList;
  String? message;
  int? statusCode;

  EquipmentModel({this.equipmentList, this.message, this.statusCode});

  EquipmentModel.fromJson(Map<String, dynamic> json) {
    if (json['equipmentList'] != null) {
      equipmentList = <MasterEquipment>[];
      json['equipmentList'].forEach((v) {
        equipmentList!.add(MasterEquipment.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (equipmentList != null) {
      data['equipmentList'] = equipmentList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}

class MasterEquipment {
  String? equipmentId;
  String? equipmentName;
  int? equipmentCode;

  MasterEquipment({this.equipmentId, this.equipmentName});

  MasterEquipment.fromJson(Map<String, dynamic> json) {
    equipmentId = json['equipmentId'];
    equipmentName = json['equipmentName'];
    equipmentCode = json['equipmentCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['equipmentId'] = equipmentId;
    data['equipmentName'] = equipmentName;
    data['equipmentCode'] = equipmentCode;
    return data;
  }
}
