class QualityControlModel {
  int? statusCode;
  String? message;
  List<QcList>? qcList;

  QualityControlModel({this.statusCode, this.message, this.qcList});

  QualityControlModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    if (json['qcList'] != null) {
      qcList = <QcList>[];
      json['qcList'].forEach((v) {
        qcList!.add(QcList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    if (qcList != null) {
      data['qcList'] = qcList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class QcList {
  String? addUserName;
  String? qcRemark;
  String? qcImage;
  int? qcDate;
  String? machineName;

  QcList(
      {this.addUserName,
      this.qcRemark,
      this.qcImage,
      this.qcDate,
      this.machineName});

  DateTime getDateTime() {
    return DateTime.fromMillisecondsSinceEpoch(qcDate!);
  }

  QcList.fromJson(Map<String, dynamic> json) {
    addUserName = json['addUserName'];
    qcRemark = json['qcRemark'];
    qcImage = json['qcImage'];
    qcDate = json['qcDate'];
    machineName = json['machineName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['addUserName'] = addUserName;
    data['qcRemark'] = qcRemark;
    data['qcImage'] = qcImage;
    data['qcDate'] = qcDate;
    data['machineName'] = machineName;
    return data;
  }
}
