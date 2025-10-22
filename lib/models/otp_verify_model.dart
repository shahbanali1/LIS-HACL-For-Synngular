import 'package:lis_desktop_app/models/master_test_department.dart';

class OTPVerifyModel {
  String? group;
  String? message;
  String? role;
  int? statusCode;
  String? token;
  String? userId;
  String? groupId;
  String? centerId;
  int? roleCode;
  String? centerName;
  String? firstName;
  String? lastName;
  String? userType;
  List<MasterTestDepartments>? masterTestDepartment;

  OTPVerifyModel({
    this.group,
    this.message,
    this.role,
    this.statusCode,
    this.token,
    this.userId,
    this.groupId,
    this.centerId,
    this.roleCode,
    this.centerName,
    this.firstName,
    this.lastName,
    this.userType,
    this.masterTestDepartment,
  });

  OTPVerifyModel.fromJson(Map<String, dynamic> json) {
    group = json['group'];
    message = json['message'];
    role = json['role'];
    statusCode = json['statusCode'];
    token = json['token'];
    userId = json['userId'];
    groupId = json['groupId'];
    centerId = json['centerId'];
    roleCode = json['roleCode'];
    centerName = json['centerName'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    userType = json['userType'];
    if (json['masterTestDepartment'] != null) {
      masterTestDepartment = <MasterTestDepartments>[];
      json['masterTestDepartment'].forEach((v) {
        masterTestDepartment!.add(MasterTestDepartments.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['group'] = group;
    data['message'] = message;
    data['role'] = role;
    data['statusCode'] = statusCode;
    data['token'] = token;
    data['userId'] = userId;
    data['groupId'] = groupId;
    data['centerId'] = centerId;
    data['roleCode'] = roleCode;
    data['centerName'] = centerName;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['userType'] = userType;
    if (masterTestDepartment != null) {
      data['masterTestDepartment'] =
          masterTestDepartment!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
