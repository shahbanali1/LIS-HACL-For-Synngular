import 'package:lis_desktop_app/models/inventory_models/item_model.dart';

class ItemListModel {
  List<ItemModel>? itemList;
  String? message;
  int? statusCode;

  ItemListModel({this.itemList, this.message, this.statusCode});

  ItemListModel.fromJson(Map<String, dynamic> json) {
    if (json['itemList'] != null) {
      itemList = <ItemModel>[];
      json['itemList'].forEach((v) {
        itemList!.add(ItemModel.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (itemList != null) {
      data['itemList'] = itemList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
