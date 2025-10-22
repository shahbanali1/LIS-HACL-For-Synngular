class Analyser {
  String? baudRate;
  String? communicationDirection;
  String? connectionMedium;
  String? connectionType;
  String? dataBit;
  String? equipmentCode;
  String? equipmentId;
  String? equipmentName;
  String? ipAddress;
  String? labId;
  String? machineName;
  String? parity;
  String? portNumber;
  String? serialPortName;
  String? machineId;
  String? systemRegistrationId;
  String? instrumentId;
  String? hostId;
  String? centerId;
  String? systemCode;

  Analyser(
      {this.baudRate,
      this.communicationDirection,
      this.connectionMedium,
      this.connectionType,
      this.dataBit,
      this.equipmentCode,
      this.equipmentId,
      this.equipmentName,
      this.ipAddress,
      this.labId,
      this.machineName,
      this.parity,
      this.portNumber,
      this.serialPortName,
      this.machineId,
      this.systemRegistrationId,
      this.instrumentId,
      this.hostId,
      this.centerId,
      this.systemCode});

  Analyser.fromJson(Map<String, dynamic> json) {
    baudRate = json['baudRate'];
    communicationDirection = json['communicationDirection'];
    connectionMedium = json['connectionMedium'];
    connectionType = json['connectionType'];
    dataBit = json['dataBit'];
    equipmentCode = json['equipmentCode'];
    equipmentId = json['equipmentId'];
    equipmentName = json['equipmentName'];
    ipAddress = json['ipAddress'];
    labId = json['labId'];
    machineName = json['machineName'];
    parity = json['parity'];
    portNumber = json['portNumber'];
    serialPortName = json['serialPortName'];
    machineId = json['machineId'];
    systemRegistrationId = json['systemRegistrationId'];
    instrumentId = json['instrumentId'];
    hostId = json['hostId'];
    centerId = json['centerId'];
    systemCode = json['systemCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['baudRate'] = baudRate;
    data['communicationDirection'] = communicationDirection;
    data['connectionMedium'] = connectionMedium;
    data['connectionType'] = connectionType;
    data['dataBit'] = dataBit;
    data['equipmentCode'] = equipmentCode;
    data['equipmentId'] = equipmentId;
    data['equipmentName'] = equipmentName;
    data['ipAddress'] = ipAddress;
    data['labId'] = labId;
    data['machineName'] = machineName;
    data['parity'] = parity;
    data['portNumber'] = portNumber;
    data['serialPortName'] = serialPortName;
    data['machineId'] = machineId;
    data['systemRegistrationId'] = systemRegistrationId;
    data['instrumentId'] = instrumentId;
    data['hostId'] = hostId;
    data['centerId'] = centerId;
    data['systemCode'] = systemCode;

    return data;
  }
}
