class LabMachineName {
  String? baudRate;
  String? connectionMode;
  String? customerId;
  String? dataBit;
  String? equipmentId;
  String? equipmentName;
  String? ipAddress;
  String? labId;
  String? machineName;
  String? parity;
  String? portNumber;
  String? serialPortName;
  String? type;

  LabMachineName(
      {this.baudRate,
      this.connectionMode,
      this.customerId,
      this.dataBit,
      this.equipmentId,
      this.equipmentName,
      this.ipAddress,
      this.labId,
      this.machineName,
      this.parity,
      this.portNumber,
      this.serialPortName,
      this.type});

  LabMachineName.fromJson(Map<String, dynamic> json) {
    baudRate = json['baudRate'];
    connectionMode = json['connectionMode'];
    customerId = json['customerId'];
    dataBit = json['dataBit'];
    equipmentId = json['equipmentId'];
    equipmentName = json['equipmentName'];
    ipAddress = json['ipAddress'];
    labId = json['labId'];
    machineName = json['machineName'];
    parity = json['parity'];
    portNumber = json['portNumber'];
    serialPortName = json['serialPortName'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['baudRate'] = baudRate;
    data['connectionMode'] = connectionMode;
    data['customerId'] = customerId;
    data['dataBit'] = dataBit;
    data['equipmentId'] = equipmentId;
    data['equipmentName'] = equipmentName;
    data['ipAddress'] = ipAddress;
    data['labId'] = labId;
    data['machineName'] = machineName;
    data['parity'] = parity;
    data['portNumber'] = portNumber;
    data['serialPortName'] = serialPortName;
    data['type'] = type;
    return data;
  }
}
