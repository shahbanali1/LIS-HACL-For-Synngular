class BarcodeDetailRequest {
  String? barcode;
  String? machineId;

  BarcodeDetailRequest({this.barcode, this.machineId});

  BarcodeDetailRequest.fromJson(Map<String, dynamic> json) {
    barcode = json['barcode'];
    machineId = json['machineId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['barcode'] = barcode;
    data['machineId'] = machineId;
    return data;
  }
}
