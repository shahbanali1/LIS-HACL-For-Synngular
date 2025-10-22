import 'package:lis_desktop_app/models/inventory_models/material_item_out_model.dart';

class MaterialIssueModel {
  int? issuedAt;
  String? issuedBy;
  List<MaterialItemOutModel>? materialIssueItems;
  String? warehouseId;

  MaterialIssueModel(
      {this.issuedAt,
      this.issuedBy,
      this.materialIssueItems,
      this.warehouseId});

  MaterialIssueModel.fromJson(Map<String, dynamic> json) {
    issuedAt = json['issuedAt'];
    issuedBy = json['issuedBy'];
    if (json['materialIssueItems'] != null) {
      materialIssueItems = <MaterialItemOutModel>[];
      json['materialIssueItems'].forEach((v) {
        materialIssueItems!.add(MaterialItemOutModel.fromJson(v));
      });
    }
    warehouseId = json['warehouseId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['issuedAt'] = issuedAt;
    data['issuedBy'] = issuedBy;
    if (materialIssueItems != null) {
      data['materialIssueItems'] =
          materialIssueItems!.map((v) => v.toJson()).toList();
    }
    data['warehouseId'] = warehouseId;
    return data;
  }
}
