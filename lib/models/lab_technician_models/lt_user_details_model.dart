class LTUserDetailsModel {
  int? statusCode;
  String? message;
  String? userId;
  String? password;
  int? departmentCode;
  String? firstName;
  String? lastName;
  String? mobileNumber;
  String? emailId;
  String? dob;
  String? gender;
  String? address;

  LTUserDetailsModel(
      {this.statusCode,
      this.message,
      this.userId,
      this.password,
      this.departmentCode,
      this.firstName,
      this.lastName,
      this.mobileNumber,
      this.emailId,
      this.dob,
      this.gender,
      this.address});

  LTUserDetailsModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    userId = json['userId'];
    password = json['password'];
    departmentCode = json['departmentCode'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobileNumber = json['mobileNumber'];
    emailId = json['emailId'];
    dob = json['dob'];
    gender = json['gender'];
    address = json['address'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    data['userId'] = userId;
    data['password'] = password;
    data['departmentCode'] = departmentCode;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobileNumber'] = mobileNumber;
    data['emailId'] = emailId;
    data['dob'] = dob;
    data['gender'] = gender;
    data['address'] = address;
    return data;
  }
}
