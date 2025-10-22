class MachineStatusUpdateRequest {
  String? machineId;
  int? statusCode;
  String? statusMessage;

  MachineStatusUpdateRequest(
      {this.machineId, this.statusCode, this.statusMessage});

  MachineStatusUpdateRequest.fromJson(Map<String, dynamic> json) {
    machineId = json['machineId'];
    statusCode = json['statusCode'];
    statusMessage = json['statusMessage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['machineId'] = machineId;
    data['statusCode'] = statusCode;
    data['statusMessage'] = statusMessage;
    return data;
  }
}
