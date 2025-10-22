class VendorModel {
  bool? active;
  String? cratedBy;
  int? createdAt;
  String? vendorAddress;
  String? vendorId;
  String? vendorName;

  VendorModel(
      {this.active,
      this.cratedBy,
      this.createdAt,
      this.vendorAddress,
      this.vendorId,
      this.vendorName});

  VendorModel.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    cratedBy = json['cratedBy'];
    createdAt = json['createdAt'];
    vendorAddress = json['vendorAddress'];
    vendorId = json['vendorId'];
    vendorName = json['vendorName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['cratedBy'] = cratedBy;
    data['createdAt'] = createdAt;
    data['vendorAddress'] = vendorAddress;
    data['vendorId'] = vendorId;
    data['vendorName'] = vendorName;
    return data;
  }
}
