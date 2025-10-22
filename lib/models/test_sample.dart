class TestSample {
  String? sampleColour;
  String? sampleName;

  TestSample({this.sampleColour, this.sampleName});

  TestSample.fromJson(Map<String, dynamic> json) {
    sampleColour = json['sampleColour'];
    sampleName = json['sampleName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sampleColour'] = sampleColour;
    data['sampleName'] = sampleName;
    return data;
  }
}
