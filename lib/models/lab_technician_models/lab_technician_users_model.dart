class LabTechnicianUsersModel {
  int? statusCode;
  String? message;
  List<UserList>? userList;

  LabTechnicianUsersModel({this.statusCode, this.message, this.userList});

  LabTechnicianUsersModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    if (json['userList'] != null) {
      userList = <UserList>[];
      json['userList'].forEach((v) {
        userList!.add(UserList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    if (userList != null) {
      data['userList'] = userList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserList {
  String? userId;
  String? fullName;
  String? mobileNumber;
  String? username;
  String? password;
  String? departmentName;

  UserList(
      {this.userId,
      this.fullName,
      this.mobileNumber,
      this.username,
      this.password,
      this.departmentName});

  UserList.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    fullName = json['fullName'];
    mobileNumber = json['mobileNumber'];
    username = json['username'];
    password = json['password'];
    departmentName = json['departmentName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    data['fullName'] = fullName;
    data['mobileNumber'] = mobileNumber;
    data['username'] = username;
    data['password'] = password;
    data['departmentName'] = departmentName;
    return data;
  }
}
