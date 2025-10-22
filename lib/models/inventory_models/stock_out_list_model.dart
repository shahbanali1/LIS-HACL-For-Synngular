import 'package:lis_desktop_app/models/inventory_models/stock_out_model.dart';

class StockOutListModel {
  List<StockOutModel>? materialIssueList;
  String? message;
  int? statusCode;

  StockOutListModel({this.materialIssueList, this.message, this.statusCode});

  StockOutListModel.fromJson(Map<String, dynamic> json) {
    if (json['materialIssueList'] != null) {
      materialIssueList = <StockOutModel>[];
      json['materialIssueList'].forEach((v) {
        materialIssueList!.add(StockOutModel.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (materialIssueList != null) {
      data['materialIssueList'] =
          materialIssueList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
