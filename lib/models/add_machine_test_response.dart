class AddMachineTestResponse {
  String? lisLabTestId;
  List<String>? lisTestNormaValueId;
  String? message;
  int? statusCode;

  AddMachineTestResponse(
      {this.lisLabTestId,
      this.lisTestNormaValueId,
      this.message,
      this.statusCode});

  AddMachineTestResponse.fromJson(Map<String, dynamic> json) {
    lisLabTestId = json['lisLabTestId'];
    lisTestNormaValueId = json['lisTestNormaValueId'].cast<String>();
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['lisLabTestId'] = lisLabTestId;
    data['lisTestNormaValueId'] = lisTestNormaValueId;
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
