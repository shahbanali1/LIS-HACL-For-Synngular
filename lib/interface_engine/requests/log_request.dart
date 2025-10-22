class LogRequest {
  String? log;
  String? head;
  String? type;

  LogRequest({this.log, this.head, this.type});

  LogRequest.fromJson(Map<String, dynamic> json) {
    log = json['log'];
    head = json['head'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['log'] = log;
    data['head'] = head;
    data['type'] = type;
    return data;
  }
}
