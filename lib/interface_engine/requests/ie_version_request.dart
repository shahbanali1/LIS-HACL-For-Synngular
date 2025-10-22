class IEVersionRequest {
  String? version;

  IEVersionRequest({this.version});

  IEVersionRequest.fromJson(Map<String, dynamic> json) {
    version = json['version'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['version'] = version;
    return data;
  }
}
