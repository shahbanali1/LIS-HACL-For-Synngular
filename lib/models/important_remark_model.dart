class ImportantRemarkModel {
  List<ImportantRemark>? importantRemark;
  String? message;
  int? statusCode;

  ImportantRemarkModel({this.importantRemark, this.message, this.statusCode});

  ImportantRemarkModel.fromJson(Map<String, dynamic> json) {
    if (json['importantRemark'] != null) {
      importantRemark = <ImportantRemark>[];
      json['importantRemark'].forEach((v) {
        importantRemark!.add(ImportantRemark.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (importantRemark != null) {
      data['importantRemark'] =
          importantRemark!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}

class ImportantRemark {
  String? bookingTestId;
  String? importantRemarkId;
  String? importantRemarkText;
  int? saveDate;
  String? saveFirstName;
  String? saveLastName;

  ImportantRemark(
      {this.bookingTestId,
      this.importantRemarkId,
      this.importantRemarkText,
      this.saveDate,
      this.saveFirstName,
      this.saveLastName});

  ImportantRemark.fromJson(Map<String, dynamic> json) {
    bookingTestId = json['bookingTestId'];
    importantRemarkId = json['importantRemarkId'];
    importantRemarkText = json['importantRemarkText'];
    saveDate = json['saveDate'];
    saveFirstName = json['saveFirstName'];
    saveLastName = json['saveLastName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['bookingTestId'] = bookingTestId;
    data['importantRemarkId'] = importantRemarkId;
    data['importantRemarkText'] = importantRemarkText;
    data['saveDate'] = saveDate;
    data['saveFirstName'] = saveFirstName;
    data['saveLastName'] = saveLastName;
    return data;
  }
}
