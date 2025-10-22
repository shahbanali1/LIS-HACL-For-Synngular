class SampleTestList {
  bool? active;
  String? sampleColour;
  String? sampleName;
  String? sampleTestId;

  SampleTestList(
      {this.active, this.sampleColour, this.sampleName, this.sampleTestId});

  SampleTestList.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    sampleColour = json['sampleColour'];
    sampleName = json['sampleName'];
    sampleTestId = json['sampleTestId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['sampleColour'] = sampleColour;
    data['sampleName'] = sampleName;
    data['sampleTestId'] = sampleTestId;
    return data;
  }

  @override
  String toString() {
    return '$sampleName';
  }
}
