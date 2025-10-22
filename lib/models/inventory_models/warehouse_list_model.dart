import 'package:lis_desktop_app/models/inventory_models/warehoue_model.dart';

class WarehouseListModel {
  String? message;
  int? statusCode;
  List<WarehouseModel>? warehouseList;

  WarehouseListModel({this.message, this.statusCode, this.warehouseList});

  WarehouseListModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    if (json['warehouseList'] != null) {
      warehouseList = <WarehouseModel>[];
      json['warehouseList'].forEach((v) {
        warehouseList!.add(WarehouseModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    if (warehouseList != null) {
      data['warehouseList'] = warehouseList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
