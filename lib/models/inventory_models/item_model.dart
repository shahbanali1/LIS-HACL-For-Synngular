class ItemModel {
  bool? active;
  int? createdAt;
  String? createdBy;
  String? itemCode;
  String? itemId;
  String? itemName;
  String? unit;

  ItemModel(
      {this.active,
      this.createdAt,
      this.createdBy,
      this.itemCode,
      this.itemId,
      this.itemName,
      this.unit});

  ItemModel.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    createdAt = json['createdAt'];
    createdBy = json['createdBy'];
    itemCode = json['itemCode'];
    itemId = json['itemId'];
    itemName = json['itemName'];
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['createdAt'] = createdAt;
    data['createdBy'] = createdBy;
    data['itemCode'] = itemCode;
    data['itemId'] = itemId;
    data['itemName'] = itemName;
    data['unit'] = unit;
    return data;
  }
}
