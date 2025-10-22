import 'package:lis_desktop_app/models/inventory_models/vendor_model.dart';

class VendorListModel {
  String? message;
  int? statusCode;
  List<VendorModel>? vendorsList;

  VendorListModel({this.message, this.statusCode, this.vendorsList});

  VendorListModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    if (json['vendorsList'] != null) {
      vendorsList = <VendorModel>[];
      json['vendorsList'].forEach((v) {
        vendorsList!.add(VendorModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    if (vendorsList != null) {
      data['vendorsList'] = vendorsList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
