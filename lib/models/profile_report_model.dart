class ProfileReportModel {
  String? message;
  List<ProfileReportList>? profileReportList;
  int? statusCode;

  ProfileReportModel({this.message, this.profileReportList, this.statusCode});

  ProfileReportModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['profileReportList'] != null) {
      profileReportList = <ProfileReportList>[];
      json['profileReportList'].forEach((v) {
        profileReportList!.add(ProfileReportList.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (profileReportList != null) {
      data['profileReportList'] =
          profileReportList!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}

class ProfileReportList {
  String? centerName;
  int? date;
  String? profileName;
  int? totalProfileAuthorizedCount;
  int? totalProfileAuthorizedPendingCount;
  int? totalProfileCount;
  int? totalProfileResultCount;
  int? totalProfileResultPendingCount;

  ProfileReportList(
      {this.centerName,
      this.date,
      this.profileName,
      this.totalProfileAuthorizedCount,
      this.totalProfileAuthorizedPendingCount,
      this.totalProfileCount,
      this.totalProfileResultCount,
      this.totalProfileResultPendingCount});

  DateTime getDateTime() {
    return DateTime.fromMillisecondsSinceEpoch(date!);
  }

  ProfileReportList.fromJson(Map<String, dynamic> json) {
    centerName = json['centerName'];
    date = json['date'];
    profileName = json['profileName'];
    totalProfileAuthorizedCount = json['totalProfileAuthorizedCount'];
    totalProfileAuthorizedPendingCount =
        json['totalProfileAuthorizedPendingCount'];
    totalProfileCount = json['totalProfileCount'];
    totalProfileResultCount = json['totalProfileResultCount'];
    totalProfileResultPendingCount = json['totalProfileResultPendingCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['centerName'] = centerName;
    data['date'] = date;
    data['profileName'] = profileName;
    data['totalProfileAuthorizedCount'] = totalProfileAuthorizedCount;
    data['totalProfileAuthorizedPendingCount'] =
        totalProfileAuthorizedPendingCount;
    data['totalProfileCount'] = totalProfileCount;
    data['totalProfileResultCount'] = totalProfileResultCount;
    data['totalProfileResultPendingCount'] = totalProfileResultPendingCount;
    return data;
  }
}
