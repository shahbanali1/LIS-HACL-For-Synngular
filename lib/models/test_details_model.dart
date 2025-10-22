class TestDetails {
  String? testName;
  int? totalCount;
  int? pendingCount;
  int? resultCount;
  String? crmId;

  TestDetails(
      {this.testName,
      this.totalCount,
      this.pendingCount,
      this.resultCount,
      this.crmId});

  TestDetails.fromJson(Map<String, dynamic> json) {
    testName = json['testName'];
    totalCount = json['totalCount'];
    pendingCount = json['pendingCount'];
    resultCount = json['resultCount'];
    crmId = json['crmId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['testName'] = testName;
    data['totalCount'] = totalCount;
    data['pendingCount'] = pendingCount;
    data['resultCount'] = resultCount;
    data['crmId'] = crmId;
    return data;
  }
}
