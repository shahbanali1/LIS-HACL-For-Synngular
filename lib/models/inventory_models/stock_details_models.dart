class StackDetails {
  String? centerName;
  String? itemCode;
  String? itemName;
  String? itemUnit;
  int? quantityAvailable;
  String? warehouseName;

  StackDetails(
      {this.centerName,
      this.itemCode,
      this.itemName,
      this.itemUnit,
      this.quantityAvailable,
      this.warehouseName});

  StackDetails.fromJson(Map<String, dynamic> json) {
    centerName = json['centerName'];
    itemCode = json['itemCode'];
    itemName = json['itemName'];
    itemUnit = json['itemUnit'];
    quantityAvailable = json['quantityAvailable'];
    warehouseName = json['warehouseName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['centerName'] = centerName;
    data['itemCode'] = itemCode;
    data['itemName'] = itemName;
    data['itemUnit'] = itemUnit;
    data['quantityAvailable'] = quantityAvailable;
    data['warehouseName'] = warehouseName;
    return data;
  }
}
