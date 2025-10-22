class TestValueRange {
  int? ageFromInDays;
  int? ageToInDays;
  String? displayRegardingFemale;
  String? displayRegardingMale;
  double? femaleCriticalMax;
  double? femaleCriticalMin;
  double? femaleNormalFrom;
  double? femaleNormalTo;
  double? maleCriticalMax;
  double? maleCriticalMin;
  double? maleNormalFrom;
  double? maleNormalTo;
  String? lisTestNormalId;

  TestValueRange(
      {this.ageFromInDays,
      this.ageToInDays,
      this.displayRegardingFemale,
      this.displayRegardingMale,
      this.femaleCriticalMax,
      this.femaleCriticalMin,
      this.femaleNormalFrom,
      this.femaleNormalTo,
      this.maleCriticalMax,
      this.maleCriticalMin,
      this.maleNormalFrom,
      this.maleNormalTo,
      this.lisTestNormalId});

  TestValueRange.fromJson(Map<String, dynamic> json) {
    ageFromInDays = json['ageFromInDays'];
    ageToInDays = json['ageToInDays'];
    displayRegardingFemale = json['displayRegardingFemale'];
    displayRegardingMale = json['displayRegardingMale'];
    femaleCriticalMax = json['femaleCriticalMax'];
    femaleCriticalMin = json['femaleCriticalMin'];
    femaleNormalFrom = json['femaleNormalFrom'];
    femaleNormalTo = json['femaleNormalTo'];
    maleCriticalMax = json['maleCriticalMax'];
    maleCriticalMin = json['maleCriticalMin'];
    maleNormalFrom = json['maleNormalFrom'];
    maleNormalTo = json['maleNormalTo'];
    lisTestNormalId = json['lisTestNormalId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ageFromInDays'] = ageFromInDays;
    data['ageToInDays'] = ageToInDays;
    data['displayRegardingFemale'] = displayRegardingFemale;
    data['displayRegardingMale'] = displayRegardingMale;
    data['femaleCriticalMax'] = femaleCriticalMax;
    data['femaleCriticalMin'] = femaleCriticalMin;
    data['femaleNormalFrom'] = femaleNormalFrom;
    data['femaleNormalTo'] = femaleNormalTo;
    data['maleCriticalMax'] = maleCriticalMax;
    data['maleCriticalMin'] = maleCriticalMin;
    data['maleNormalFrom'] = maleNormalFrom;
    data['maleNormalTo'] = maleNormalTo;
    data['lisTestNormalId'] = lisTestNormalId;
    return data;
  }
}
