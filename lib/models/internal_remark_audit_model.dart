class InternalRemarkAuditModel {
  int? statusCode;
  String? message;
  List<ImportantRemarkAuditList>? importantRemarkAuditList;

  InternalRemarkAuditModel(
      {this.statusCode, this.message, this.importantRemarkAuditList});

  InternalRemarkAuditModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    if (json['importantRemarkAuditList'] != null) {
      importantRemarkAuditList = <ImportantRemarkAuditList>[];
      json['importantRemarkAuditList'].forEach((v) {
        importantRemarkAuditList!.add(ImportantRemarkAuditList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    if (importantRemarkAuditList != null) {
      data['importantRemarkAuditList'] =
          importantRemarkAuditList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ImportantRemarkAuditList {
  String? importantRemarkId;
  String? bookingTestId;
  String? importantRemarkText;
  String? saveFirstName;
  String? saveLastName;
  String? deleteFirstName;
  String? deleteLastName;
  int? saveDate;
  int? deleteDate;

  ImportantRemarkAuditList(
      {this.importantRemarkId,
      this.bookingTestId,
      this.importantRemarkText,
      this.saveFirstName,
      this.saveLastName,
      this.deleteFirstName,
      this.deleteLastName,
      this.saveDate,
      this.deleteDate});

  ImportantRemarkAuditList.fromJson(Map<String, dynamic> json) {
    importantRemarkId = json['importantRemarkId'];
    bookingTestId = json['bookingTestId'];
    importantRemarkText = json['importantRemarkText'];
    saveFirstName = json['saveFirstName'] ?? "";
    saveLastName = json['saveLastName'] ?? "";
    deleteFirstName = json['deleteFirstName'] ?? "";
    deleteLastName = json['deleteLastName'] ?? "";
    saveDate = json['saveDate'] ?? 0;
    deleteDate = json['deleteDate'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['importantRemarkId'] = importantRemarkId;
    data['bookingTestId'] = bookingTestId;
    data['importantRemarkText'] = importantRemarkText;
    data['saveFirstName'] = saveFirstName;
    data['saveLastName'] = saveLastName;
    data['deleteFirstName'] = deleteFirstName;
    data['deleteLastName'] = deleteLastName;
    data['saveDate'] = saveDate;
    data['deleteDate'] = deleteDate;
    return data;
  }
}
