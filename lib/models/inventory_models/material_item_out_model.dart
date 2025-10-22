class MaterialItemOutModel {
  String? itemId;
  int? quantity;
  String? itemName;

  MaterialItemOutModel({this.itemId, this.quantity, this.itemName});

  MaterialItemOutModel.fromJson(Map<String, dynamic> json) {
    itemId = json['itemId'];
    quantity = json['quantity'];
    itemName = json['itemName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['itemId'] = itemId;
    data['quantity'] = quantity;
    data['itemName'] = itemName;
    return data;
  }
}
