import 'dart:convert';

class WarehouseModel {
  bool? active;
  String? centerId;
  int? cratedAt;
  String? createdBy;
  String? warehouseId;
  String? warehouseName;

  WarehouseModel(
      {this.active,
      this.centerId,
      this.cratedAt,
      this.createdBy,
      this.warehouseId,
      this.warehouseName});

  WarehouseModel.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    centerId = json['centerId'];
    cratedAt = json['cratedAt'];
    createdBy = json['createdBy'];
    warehouseId = json['warehouseId'];
    warehouseName = json['warehouseName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['centerId'] = centerId;
    data['cratedAt'] = cratedAt;
    data['createdBy'] = createdBy;
    data['warehouseId'] = warehouseId;
    data['warehouseName'] = warehouseName;
    return data;
  }

  static String encode(List<WarehouseModel> warehouse) => json.encode(
        warehouse.toList(),
      );

  static List<WarehouseModel> decode(String warehouse) =>
      (json.decode(warehouse) as List<dynamic>)
          .map<WarehouseModel>((item) => WarehouseModel.fromJson(item))
          .toList();
}
