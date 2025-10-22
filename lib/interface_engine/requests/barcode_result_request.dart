class BarcodeResultRequest {
  String? machineId;
  String? barcode;
  String? testCode;
  String? resultVaue;
  String? resultUnit;
  int? testFinishedAt;

  BarcodeResultRequest(
      {this.machineId,
      this.barcode,
      this.testCode,
      this.resultVaue,
      this.resultUnit,
      this.testFinishedAt});

  BarcodeResultRequest.fromJson(Map<String, dynamic> json) {
    machineId = json['machineId'];
    barcode = json['barcode'];
    testCode = json['testCode'];
    resultVaue = json['resultVaue'];
    resultUnit = json['resultUnit'];
    testFinishedAt = json['testFinishedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['machineId'] = machineId;
    data['barcode'] = barcode;
    data['testCode'] = testCode;
    data['resultVaue'] = resultVaue;
    data['resultUnit'] = resultUnit;
    data['testFinishedAt'] = testFinishedAt;
    return data;
  }
}
