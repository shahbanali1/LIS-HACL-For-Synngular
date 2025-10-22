class TestHelpValue {
  String? helpValue;
  bool? isAbnormal;
  bool? isReferenceValue;

  TestHelpValue({this.helpValue, this.isAbnormal, this.isReferenceValue});

  TestHelpValue.fromJson(Map<String, dynamic> json) {
    helpValue = json['result'];
    isAbnormal = json['abnormal'];
    isReferenceValue = json['referenceValue'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['result'] = helpValue;
    data['abnormal'] = isAbnormal;
    data['referenceValue'] = isReferenceValue;
    return data;
  }
}
