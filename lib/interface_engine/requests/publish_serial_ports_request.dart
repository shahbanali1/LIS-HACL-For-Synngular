class PublishSerialPortsRequest {
  List<String>? ports;

  PublishSerialPortsRequest({this.ports});

  PublishSerialPortsRequest.fromJson(Map<String, dynamic> json) {
    ports = json['ports'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ports'] = ports;
    return data;
  }
}
