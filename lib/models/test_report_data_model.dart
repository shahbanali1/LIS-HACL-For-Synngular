class TestReportDataModel {
  int? statusCode;
  String? message;
  String? doctorName;
  String? doctorSignature;
  String? userName;
  String? age;
  String? gender;
  String? orderId;
  String? himsId;
  String? sample;
  int? collectedOn;
  int? receivedOn;
  int? reportedOn;
  String? refBy;
  String? imgFooter;
  String? imgHeader;
  List<TestResults>? testResults;
  List<DoctorProfile>? doctorProfile;

  TestReportDataModel(
      {this.statusCode,
      this.message,
      this.doctorName,
      this.doctorSignature,
      this.userName,
      this.age,
      this.gender,
      this.orderId,
      this.himsId,
      this.sample,
      this.collectedOn,
      this.receivedOn,
      this.reportedOn,
      this.refBy,
      this.imgFooter,
      this.imgHeader,
      this.testResults,
      this.doctorProfile});

  TestReportDataModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    message = json['message'];
    doctorName = json['doctorName'];
    doctorSignature = json['doctorSignature'];
    userName = json['userName'];
    age = json['age'];
    gender = json['gender'];
    orderId = json['orderId'];
    himsId = json['himsId'];
    sample = json['sample'];
    collectedOn = json['collectedOn'];
    receivedOn = json['receivedOn'];
    reportedOn = json['reportedOn'];
    refBy = json['refBy'];
    imgFooter = json['imgFooter'];
    imgHeader = json['imgHeader'];
    if (json['testResults'] != null) {
      testResults = <TestResults>[];
      json['testResults'].forEach((v) {
        testResults!.add(TestResults.fromJson(v));
      });
    }
    if (json['doctorProfile'] != null) {
      doctorProfile = <DoctorProfile>[];
      json['doctorProfile'].forEach((v) {
        doctorProfile!.add(DoctorProfile.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['message'] = message;
    data['doctorName'] = doctorName;
    data['doctorSignature'] = doctorSignature;
    data['userName'] = userName;
    data['age'] = age;
    data['gender'] = gender;
    data['orderId'] = orderId;
    data['himsId'] = himsId;
    data['sample'] = sample;
    data['collectedOn'] = collectedOn;
    data['receivedOn'] = receivedOn;
    data['reportedOn'] = reportedOn;
    data['refBy'] = refBy;
    data['imgFooter'] = imgFooter;
    data['imgHeader'] = imgHeader;
    if (testResults != null) {
      data['testResults'] = testResults!.map((v) => v.toJson()).toList();
    }
    if (doctorProfile != null) {
      data['doctorProfile'] = doctorProfile!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TestResults {
  String? profileName;
  String? investigationTitle;
  String? investigationSubTitle;
  double? observedValue;
  String? unit;
  double? biologicalRefMin;
  double? biologicalRefMax;
  int? resultFlag;

  TestResults(
      {this.profileName,
      this.investigationTitle,
      this.investigationSubTitle,
      this.observedValue,
      this.unit,
      this.biologicalRefMin,
      this.biologicalRefMax,
      this.resultFlag});

  TestResults.fromJson(Map<String, dynamic> json) {
    profileName = json['profileName'];
    investigationTitle = json['investigationTitle'];
    investigationSubTitle = json['investigationSubTitle'];
    observedValue = json['observedValue'];
    unit = json['unit'];
    biologicalRefMin = json['biologicalRefMin'];
    biologicalRefMax = json['biologicalRefMax'];
    resultFlag = json['resultFlag'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['profileName'] = profileName;
    data['investigationTitle'] = investigationTitle;
    data['investigationSubTitle'] = investigationSubTitle;
    data['observedValue'] = observedValue;
    data['unit'] = unit;
    data['biologicalRefMin'] = biologicalRefMin;
    data['biologicalRefMax'] = biologicalRefMax;
    data['resultFlag'] = resultFlag;
    return data;
  }
}

class DoctorProfile {
  String? doctorName;
  String? doctorSignature;

  DoctorProfile({this.doctorName, this.doctorSignature});

  DoctorProfile.fromJson(Map<String, dynamic> json) {
    doctorName = json['doctorName'];
    doctorSignature = json['doctorSignature'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['doctorName'] = doctorName;
    data['doctorSignature'] = doctorSignature;
    return data;
  }
}
