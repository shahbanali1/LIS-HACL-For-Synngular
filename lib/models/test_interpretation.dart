class TestInterpretation {
  String? interpretationText;
  bool? printProfile;
  bool? printTest;

  TestInterpretation(
      {this.interpretationText, this.printProfile, this.printTest});

  TestInterpretation.fromJson(Map<String, dynamic> json) {
    interpretationText = json['interpretationText'];
    printProfile = json['printProfile'];
    printTest = json['printTest'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['interpretationText'] = interpretationText;
    data['printProfile'] = printProfile;
    data['printTest'] = printTest;
    return data;
  }
}
