class StockOutModel {
  int? createdAt;
  List<ImsMaterialIssueItemList>? imsMaterialIssueItemList;
  int? issuedAt;
  String? issuedBy;
  String? issuedName;
  String? materialIssueId;
  String? warehouseName;

  StockOutModel(
      {this.createdAt,
      this.imsMaterialIssueItemList,
      this.issuedAt,
      this.issuedBy,
      this.issuedName,
      this.materialIssueId,
      this.warehouseName});

  StockOutModel.fromJson(Map<String, dynamic> json) {
    createdAt = json['createdAt'];
    if (json['imsMaterialIssueItemList'] != null) {
      imsMaterialIssueItemList = <ImsMaterialIssueItemList>[];
      json['imsMaterialIssueItemList'].forEach((v) {
        imsMaterialIssueItemList!.add(ImsMaterialIssueItemList.fromJson(v));
      });
    }
    issuedAt = json['issuedAt'];
    issuedBy = json['issuedBy'];
    issuedName = json['issuedName'];
    materialIssueId = json['materialIssueId'];
    warehouseName = json['warehouseName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['createdAt'] = createdAt;
    if (imsMaterialIssueItemList != null) {
      data['imsMaterialIssueItemList'] =
          imsMaterialIssueItemList!.map((v) => v.toJson()).toList();
    }
    data['issuedAt'] = issuedAt;
    data['issuedBy'] = issuedBy;
    data['issuedName'] = issuedName;
    data['materialIssueId'] = materialIssueId;
    data['warehouseName'] = warehouseName;
    return data;
  }
}

class ImsMaterialIssueItemList {
  int? createdAt;
  String? itemName;
  String? materialIssueId;
  String? materialIssueItemId;
  int? quantity;

  ImsMaterialIssueItemList(
      {this.createdAt,
      this.itemName,
      this.materialIssueId,
      this.materialIssueItemId,
      this.quantity});

  ImsMaterialIssueItemList.fromJson(Map<String, dynamic> json) {
    createdAt = json['createdAt'];
    itemName = json['itemName'];
    materialIssueId = json['materialIssueId'];
    materialIssueItemId = json['materialIssueItemId'];
    quantity = json['quantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['createdAt'] = createdAt;
    data['itemName'] = itemName;
    data['materialIssueId'] = materialIssueId;
    data['materialIssueItemId'] = materialIssueItemId;
    data['quantity'] = quantity;
    return data;
  }
}
