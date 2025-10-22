class VersionUpdateModel {
  int? statusCode;
  String? message;
  String? versionCount;
  String? userVersion;
  String? previewVersion;
  String? currentVersion;
  bool? forceUpdate;
  String? updateType;
  String? updateDescription;
  int? createdAt;
  bool? updateActive;
  bool? active;

  VersionUpdateModel(
      {this.statusCode,
      this.message,
      this.versionCount,
      this.userVersion,
      this.previewVersion,
      this.currentVersion,
      this.forceUpdate,
      this.updateType,
      this.updateDescription,
      this.createdAt,
      this.updateActive,
      this.active});

  VersionUpdateModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    versionCount = json['versionCount'];
    userVersion = json['userVersion'];
    previewVersion = json['previewVersion'];
    currentVersion = json['currentVersion'];
    forceUpdate = json['forceUpdate'];
    updateType = json['updateType'];
    updateDescription = json['update_description'];
    createdAt = json['createdAt'];
    updateActive = json['updateActive'];
    active = json['active'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    data['versionCount'] = versionCount;
    data['userVersion'] = userVersion;
    data['previewVersion'] = previewVersion;
    data['currentVersion'] = currentVersion;
    data['forceUpdate'] = forceUpdate;
    data['updateType'] = updateType;
    data['update_description'] = updateDescription;
    data['createdAt'] = createdAt;
    data['updateActive'] = updateActive;
    data['active'] = active;
    return data;
  }
}
