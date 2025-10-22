import 'package:lis_desktop_app/models/master_test_department.dart';

class MasterDepartmentModel {
  List<MasterTestDepartments>? masterTestDepartments;
  String? message;
  int? statusCode;

  MasterDepartmentModel(
      {this.masterTestDepartments, this.message, this.statusCode});

  MasterDepartmentModel.fromJson(Map<String, dynamic> json) {
    if (json['masterTestDepartments'] != null) {
      masterTestDepartments = <MasterTestDepartments>[];
      json['masterTestDepartments'].forEach((v) {
        masterTestDepartments!.add(MasterTestDepartments.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (masterTestDepartments != null) {
      data['masterTestDepartments'] =
          masterTestDepartments!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
