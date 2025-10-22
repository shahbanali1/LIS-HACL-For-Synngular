class VerifyTokenResponse {
  String? message;
  int? statusCode;

  VerifyTokenResponse({this.message, this.statusCode});

  VerifyTokenResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
