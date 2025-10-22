class UpdateBookingSyncStatusRequest {
  bool? sentBookingStatus;
  List<String>? testInfoIdList;

  UpdateBookingSyncStatusRequest({this.sentBookingStatus, this.testInfoIdList});

  UpdateBookingSyncStatusRequest.fromJson(Map<String, dynamic> json) {
    sentBookingStatus = json['sentBookingStatus'];
    testInfoIdList = json['testInfoIdList'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sentBookingStatus'] = sentBookingStatus;
    data['testInfoIdList'] = testInfoIdList;
    return data;
  }
}
