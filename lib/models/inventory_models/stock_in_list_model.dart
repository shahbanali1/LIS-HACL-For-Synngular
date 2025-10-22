import 'package:lis_desktop_app/models/inventory_models/stock_in_model.dart';

class StockInListModel {
  String? message;
  List<StockInModel>? purchaseList;
  int? statusCode;

  StockInListModel({this.message, this.purchaseList, this.statusCode});

  StockInListModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['purchaseList'] != null) {
      purchaseList = <StockInModel>[];
      json['purchaseList'].forEach((v) {
        purchaseList!.add(StockInModel.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (purchaseList != null) {
      data['purchaseList'] = purchaseList!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}
