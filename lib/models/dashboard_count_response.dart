class DashboardCountResponse {
  String? message;
  String? name;
  int? statusCode;
  int? value;

  DashboardCountResponse(
      {this.message, this.name, this.statusCode, this.value});

  DashboardCountResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    name = json['name'];
    statusCode = json['statusCode'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['name'] = name;
    data['statusCode'] = statusCode;
    data['value'] = value;
    return data;
  }
}
