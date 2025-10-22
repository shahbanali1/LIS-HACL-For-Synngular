class LabTechnicianModel {
  String? fullName;
  String? message;
  String? password;
  int? statusCode;
  String? username;

  LabTechnicianModel(
      {this.fullName,
      this.message,
      this.password,
      this.statusCode,
      this.username});

  LabTechnicianModel.fromJson(Map<String, dynamic> json) {
    fullName = json['fullName'];
    message = json['message'];
    password = json['password'];
    statusCode = json['statusCode'];
    username = json['username'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullName'] = fullName;
    data['message'] = message;
    data['password'] = password;
    data['statusCode'] = statusCode;
    data['username'] = username;
    return data;
  }
}
