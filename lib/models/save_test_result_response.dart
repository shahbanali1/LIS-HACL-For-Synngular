class SaveTestResultResponse {
  String? lisPatientResultId;
  String? message;
  int? statusCode;

  SaveTestResultResponse(
      {this.lisPatientResultId, this.message, this.statusCode});

  SaveTestResultResponse.fromJson(Map<String, dynamic> json) {
    lisPatientResultId = json['lisPatientResultId'];
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['lisPatientResultId'] = lisPatientResultId;
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}
