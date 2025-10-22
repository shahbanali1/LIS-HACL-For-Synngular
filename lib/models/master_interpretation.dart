class MasterInterpretation {
  bool? active;
  int? crmTestId;
  String? interpretationId;
  String? interpretationText;
  String? interpretationHtml;
  String? interpretationJson;
  bool? printProfile;
  bool? printTest;

  MasterInterpretation(
      {this.active,
      this.crmTestId,
      this.interpretationId,
      this.interpretationText,
      this.printProfile,
      this.printTest});

  MasterInterpretation.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    crmTestId = json['crmTestId'];
    interpretationId = json['interpretationId'];
    interpretationText = json['interpretationText'];
    interpretationHtml = json['interpretationHtml'];
    interpretationJson = json['interpretationJson'];
    printProfile = json['printProfile'];
    printTest = json['printTest'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['crmTestId'] = crmTestId;
    data['interpretationId'] = interpretationId;
    data['interpretationText'] = interpretationText;
    data['interpretationHtml'] = interpretationHtml;
    data['interpretationJson'] = interpretationJson;
    data['printProfile'] = printProfile;
    data['printTest'] = printTest;
    return data;
  }
}
