import 'dart:convert';

class MasterTestDepartments {
  String? masterTestDepartmentId;
  String? masterTestDepartmentName;

  MasterTestDepartments(
      {this.masterTestDepartmentId, this.masterTestDepartmentName});

  MasterTestDepartments.fromJson(Map<String, dynamic> json) {
    masterTestDepartmentId = json['masterTestDepartmentId'];
    masterTestDepartmentName = json['masterTestDepartmentName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['masterTestDepartmentId'] = masterTestDepartmentId;
    data['masterTestDepartmentName'] = masterTestDepartmentName;
    return data;
  }

  static String encode(List<MasterTestDepartments> department) => json.encode(
        // department
        //     .map<Map<String, dynamic>>(
        //         (department) => MasterTestDepartments.toMap(department))
        //     .toList(),
        department.toList(),
      );

  static List<MasterTestDepartments> decode(String department) =>
      (json.decode(department) as List<dynamic>)
          .map<MasterTestDepartments>(
              (item) => MasterTestDepartments.fromJson(item))
          .toList();
}
