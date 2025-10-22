class MaterialItemInModel {
  double? amount;
  String? itemId;
  double? quantity;
  double? rate;
  double? tax;
  String? warehouseId;
  String? warehouseName;
  String? itemName;

  MaterialItemInModel(
      {this.amount,
      this.itemId,
      this.quantity,
      this.rate,
      this.tax,
      this.warehouseId,
      this.warehouseName,
      this.itemName});

  MaterialItemInModel.fromJson(Map<String, dynamic> json) {
    amount = json['amount'];
    itemId = json['itemId'];
    quantity = json['quantity'];
    rate = json['rate'];
    tax = json['tax'];
    warehouseId = json['warehouseId'];
    warehouseName = json['warehouseName'];
    itemName = json['itemName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount'] = amount;
    data['itemId'] = itemId;
    data['quantity'] = quantity;
    data['rate'] = rate;
    data['tax'] = tax;
    data['warehouseId'] = warehouseId;
    data['warehouseName'] = warehouseName;
    data['itemName'] = itemName;
    return data;
  }
}
