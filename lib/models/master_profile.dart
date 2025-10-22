import 'package:lis_desktop_app/models/master_test_model.dart';

class MasterProfile {
  bool? active;
  int? crmProfileId;
  String? masterProfileId;
  List<MasterTest>? masterTestList;
  String? profileName;
  List<String> crmTestIdList = [];

  MasterProfile({
    this.active,
    this.crmProfileId,
    this.masterProfileId,
    this.masterTestList,
    this.profileName,
  });

  MasterProfile.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    crmProfileId = json['crmProfileId'];
    masterProfileId = json['masterProfileId'];
    if (json['masterTest'] != null) {
      masterTestList = <MasterTest>[];
      json['masterTest'].forEach((v) {
        masterTestList!.add(MasterTest.fromJson(v));
      });
    }
    profileName = json['profileName'];

    if (json["crmTestId"] != null) {
      crmTestIdList = <String>[];
      json["crmTestId"].forEach((v) {
        crmTestIdList.add(v);
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['crmProfileId'] = crmProfileId;
    data['masterProfileId'] = masterProfileId;
    if (masterTestList != null) {
      data['masterTest'] = masterTestList!.map((v) => v.toJson()).toList();
    }
    data['profileName'] = profileName;
    // ignore: unnecessary_null_comparison
    if (crmTestIdList != null) {
      data['crmTestId'] = crmTestIdList.map((v) => v).toList();
    }
    return data;
  }
}

// class MasterProfile {
//   bool? active;
//   int? crmProfileId;
//   String? masterProfileId;
//   String? profileName;
//   List<String>? crmTestId;

//   MasterProfile(
//       {this.active,
//       this.crmProfileId,
//       this.masterProfileId,
//       this.profileName,
//       this.crmTestId});

//   MasterProfile.fromJson(Map<String, dynamic> json) {
//     active = json['active'];
//     crmProfileId = json['crmProfileId'];
//     masterProfileId = json['masterProfileId'];
//     profileName = json['profileName'];
//     crmTestId = json['crmTestId'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['active'] = active;
//     data['crmProfileId'] = crmProfileId;
//     data['masterProfileId'] = masterProfileId;
//     data['profileName'] = profileName;
//     data['crmTestId'] = crmTestId;
//     return data;
//   }
// }
