import 'package:lis_desktop_app/models/master_profile.dart';

class MasterProfileModel {
  List<MasterProfile>? masterProfileList;
  String? message;
  int? statusCode;
  String? masterProfileId;

  MasterProfileModel(
      {this.masterProfileList,
      this.message,
      this.statusCode,
      this.masterProfileId});

  MasterProfileModel.fromJson(Map<String, dynamic> json) {
    if (json['masterProfileList'] != null) {
      masterProfileList = <MasterProfile>[];
      json['masterProfileList'].forEach((v) {
        masterProfileList!.add(MasterProfile.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
    masterProfileId = json['masterProfileId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (masterProfileList != null) {
      data['masterProfileList'] =
          masterProfileList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['masterProfileId'] = masterProfileId;
    return data;
  }
}





// class MasterProfileModel {
//   List<MasterProfile>? masterProfileList;
//   String? message;
//   int? statusCode;
//   String? masterProfileId;

//   MasterProfileModel(
//       {this.masterProfileList,
//       this.message,
//       this.statusCode,
//       this.masterProfileId});

//   MasterProfileModel.fromJson(Map<String, dynamic> json) {
//     if (json['masterProfileList'] != null) {
//       masterProfileList = <MasterProfile>[];
//       json['masterProfileList'].forEach((v) {
//         masterProfileList!.add(MasterProfile.fromJson(v));
//       });
//     }
//     message = json['message'];
//     statusCode = json['statusCode'];
//     masterProfileId = json['masterProfileId'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     if (masterProfileList != null) {
//       data['masterProfileList'] =
//           masterProfileList!.map((v) => v.toJson()).toList();
//     }
//     data['message'] = message;
//     data['statusCode'] = statusCode;
//     data['masterProfileId'] = masterProfileId;
//     return data;
//   }
// }
