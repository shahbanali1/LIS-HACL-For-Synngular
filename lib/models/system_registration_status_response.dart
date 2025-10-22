class SystemRegistrationStatusResponse {
  bool? active;
  bool? approved;
  String? labId;
  String? message;
  int? statusCode;
  String? systemCode;
  String? systemRegistrationId;
  int? systemStatusCode;

  SystemRegistrationStatusResponse({
    this.active,
    this.approved,
    this.labId,
    this.message,
    this.statusCode,
    this.systemCode,
    this.systemRegistrationId,
    this.systemStatusCode,
  });

  SystemRegistrationStatusResponse.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    approved = json['approved'];
    labId = json['labId'];
    message = json['message'];
    statusCode = json['statusCode'];
    systemCode = json['systemCode'];
    systemRegistrationId = json['systemRegistrationId'];
    systemStatusCode = json['systemStatusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['approved'] = approved;
    data['labId'] = labId;
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['systemCode'] = systemCode;
    data['systemRegistrationId'] = systemRegistrationId;
    data['systemStatusCode'] = systemStatusCode;
    return data;
  }
}
