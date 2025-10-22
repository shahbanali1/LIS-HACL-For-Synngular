class AddMachineResponse {
  String? lisMachineId;
  String? message;
  int? statusCode;

  AddMachineResponse({this.lisMachineId, this.message, this.statusCode});

  AddMachineResponse.fromJson(Map<String, dynamic> json) {
    lisMachineId = json['lisMachineId'];
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['lisMachineId'] = lisMachineId;
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
