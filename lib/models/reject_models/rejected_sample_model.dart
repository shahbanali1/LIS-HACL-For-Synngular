class RejectedSampleModel {
  String? message;
  List<RejectSampleList>? rejectSampleList;
  int? statusCode;

  RejectedSampleModel({this.message, this.rejectSampleList, this.statusCode});

  RejectedSampleModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['rejectSampleList'] != null) {
      rejectSampleList = <RejectSampleList>[];
      json['rejectSampleList'].forEach((v) {
        rejectSampleList!.add(RejectSampleList.fromJson(v));
      });
    }
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (rejectSampleList != null) {
      data['rejectSampleList'] =
          rejectSampleList!.map((v) => v.toJson()).toList();
    }
    data['statusCode'] = statusCode;
    return data;
  }
}

class RejectSampleList {
  int? ageTimestamp;
  String? barcode;
  int? bookingDate;
  String? firstName;
  String? gender;
  String? hmisNo;
  String? lastName;
  String? orderNumber;
  String? registrationType;
  String? rejectedBy;
  String? rejectionRegion;
  String? testName;

  RejectSampleList(
      {this.ageTimestamp,
      this.barcode,
      this.bookingDate,
      this.firstName,
      this.gender,
      this.hmisNo,
      this.lastName,
      this.orderNumber,
      this.registrationType,
      this.rejectedBy,
      this.rejectionRegion,
      this.testName});

  RejectSampleList.fromJson(Map<String, dynamic> json) {
    ageTimestamp = json['ageTimestamp'];
    barcode = json['barcode'];
    bookingDate = json['bookingDate'];
    firstName = json['firstName'];
    gender = json['gender'];
    hmisNo = json['hmisNo'];
    lastName = json['lastName'];
    orderNumber = json['orderNumber'];
    registrationType = json['registrationType'];
    rejectedBy = json['rejectedBy'];
    rejectionRegion = json['rejectionRegion'];
    testName = json['testName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ageTimestamp'] = ageTimestamp;
    data['barcode'] = barcode;
    data['bookingDate'] = bookingDate;
    data['firstName'] = firstName;
    data['gender'] = gender;
    data['hmisNo'] = hmisNo;
    data['lastName'] = lastName;
    data['orderNumber'] = orderNumber;
    data['registrationType'] = registrationType;
    data['rejectedBy'] = rejectedBy;
    data['rejectionRegion'] = rejectionRegion;
    data['testName'] = testName;
    return data;
  }
}
