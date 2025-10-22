import 'package:lis_desktop_app/models/inventory_models/stock_details_models.dart';

class StockInHandListModel {
  String? message;
  List<StackDetails>? stackDetails;
  int? statusCode;

  StockInHandListModel({this.message, this.stackDetails, this.statusCode});

  StockInHandListModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['stackDetails'] != null) {
      stackDetails = <StackDetails>[];
      json['stackDetails'].forEach((v) {
        stackDetails!.add(StackDetails.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (stackDetails != null) {
      data['stackDetails'] = stackDetails!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}
