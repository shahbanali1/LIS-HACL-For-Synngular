class StockInModel {
  int? createdAt;
  double? poAmount;
  int? poDate;
  String? poNumber;
  String? purchaseId;
  List<PurchaseItemList>? purchaseItemList;
  int? receiveDate;
  String? receivedBy;
  double? taxAmount;
  String? vendorName;

  StockInModel(
      {this.createdAt,
      this.poAmount,
      this.poDate,
      this.poNumber,
      this.purchaseId,
      this.purchaseItemList,
      this.receiveDate,
      this.receivedBy,
      this.taxAmount,
      this.vendorName});

  StockInModel.fromJson(Map<String, dynamic> json) {
    createdAt = json['createdAt'];
    poAmount = json['poAmount'];
    poDate = json['poDate'];
    poNumber = json['poNumber'];
    purchaseId = json['purchaseId'];
    if (json['purchaseItemList'] != null) {
      purchaseItemList = <PurchaseItemList>[];
      json['purchaseItemList'].forEach((v) {
        purchaseItemList!.add(PurchaseItemList.fromJson(v));
      });
    }
    receiveDate = json['receiveDate'];
    receivedBy = json['receivedBy'];
    taxAmount = json['taxAmount'];
    vendorName = json['vendorName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['createdAt'] = createdAt;
    data['poAmount'] = poAmount;
    data['poDate'] = poDate;
    data['poNumber'] = poNumber;
    data['purchaseId'] = purchaseId;
    if (purchaseItemList != null) {
      data['purchaseItemList'] =
          purchaseItemList!.map((v) => v.toJson()).toList();
    }
    data['receiveDate'] = receiveDate;
    data['receivedBy'] = receivedBy;
    data['taxAmount'] = taxAmount;
    data['vendorName'] = vendorName;
    return data;
  }
}

class PurchaseItemList {
  double? amount;
  int? createdAt;
  String? itemName;
  String? purchaseId;
  String? purchaseItemsId;
  int? quantity;
  String? rate;
  double? tax;
  String? warehouseName;

  PurchaseItemList(
      {this.amount,
      this.createdAt,
      this.itemName,
      this.purchaseId,
      this.purchaseItemsId,
      this.quantity,
      this.rate,
      this.tax,
      this.warehouseName});

  PurchaseItemList.fromJson(Map<String, dynamic> json) {
    amount = json['amount'];
    createdAt = json['createdAt'];
    itemName = json['itemName'];
    purchaseId = json['purchaseId'];
    purchaseItemsId = json['purchaseItemsId'];
    quantity = json['quantity'];
    rate = json['rate'];
    tax = json['tax'];
    warehouseName = json['warehouseName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount'] = amount;
    data['createdAt'] = createdAt;
    data['itemName'] = itemName;
    data['purchaseId'] = purchaseId;
    data['purchaseItemsId'] = purchaseItemsId;
    data['quantity'] = quantity;
    data['rate'] = rate;
    data['tax'] = tax;
    data['warehouseName'] = warehouseName;
    return data;
  }
}
