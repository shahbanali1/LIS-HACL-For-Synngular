class CenterNameModel {
  List<String>? centerName;
  String? message;
  int? statusCode;

  CenterNameModel({this.centerName, this.message, this.statusCode});

  CenterNameModel.fromJson(Map<String, dynamic> json) {
    centerName = json['centerName'].cast<String>();
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['centerName'] = centerName;
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
