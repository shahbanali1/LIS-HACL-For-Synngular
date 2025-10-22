import 'package:lis_desktop_app/models/inventory_models/material_item_in_model.dart';

class MaterialAddModel {
  double? poAmount;
  int? poDate;
  String? poNumber;
  List<MaterialItemInModel>? purchaseItems;
  int? receiveDate;
  String? receivedBy;
  double? taxAmount;
  String? vendorId;

  MaterialAddModel(
      {this.poAmount,
      this.poDate,
      this.poNumber,
      this.purchaseItems,
      this.receiveDate,
      this.receivedBy,
      this.taxAmount,
      this.vendorId});

  MaterialAddModel.fromJson(Map<String, dynamic> json) {
    poAmount = json['poAmount'];
    poDate = json['poDate'];
    poNumber = json['poNumber'];
    if (json['purchaseItems'] != null) {
      purchaseItems = <MaterialItemInModel>[];
      json['purchaseItems'].forEach((v) {
        purchaseItems!.add(MaterialItemInModel.fromJson(v));
      });
    }
    receiveDate = json['receiveDate'];
    receivedBy = json['receivedBy'];
    taxAmount = json['taxAmount'];
    vendorId = json['vendorId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['poAmount'] = poAmount;
    data['poDate'] = poDate;
    data['poNumber'] = poNumber;
    if (purchaseItems != null) {
      data['purchaseItems'] = purchaseItems!.map((v) => v.toJson()).toList();
    }
    data['receiveDate'] = receiveDate;
    data['receivedBy'] = receivedBy;
    data['taxAmount'] = taxAmount;
    data['vendorId'] = vendorId;
    return data;
  }
}
