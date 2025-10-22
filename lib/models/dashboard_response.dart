class DashboardResponse {
  String? message;
  int? statusCode;
  int? totalResultToAuthorize;
  int? totalTestAuthorized;
  int? totalTestBooked;
  int? totalTestResultAvailable;
  int? totalTestWithNoResult;

  DashboardResponse(
      {this.message,
      this.statusCode,
      this.totalResultToAuthorize,
      this.totalTestAuthorized,
      this.totalTestBooked,
      this.totalTestResultAvailable,
      this.totalTestWithNoResult});

  DashboardResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    totalResultToAuthorize = json['totalResultToAuthorize'];
    totalTestAuthorized = json['totalTestAuthorized'];
    totalTestBooked = json['totalTestBooked'];
    totalTestResultAvailable = json['totalTestResultAvailable'];
    totalTestWithNoResult = json['totalTestWithNoResult'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['totalResultToAuthorize'] = totalResultToAuthorize;
    data['totalTestAuthorized'] = totalTestAuthorized;
    data['totalTestBooked'] = totalTestBooked;
    data['totalTestResultAvailable'] = totalTestResultAvailable;
    data['totalTestWithNoResult'] = totalTestWithNoResult;
    return data;
  }
}
