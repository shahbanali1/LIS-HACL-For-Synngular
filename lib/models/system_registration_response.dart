class SystemRegistrationResponse {
  String? message;
  int? statusCode;
  String? systemRegistrationId;

  SystemRegistrationResponse(
      {this.message, this.statusCode, this.systemRegistrationId});

  SystemRegistrationResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    systemRegistrationId = json['systemRegistrationId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['systemRegistrationId'] = systemRegistrationId;
    return data;
  }
}
