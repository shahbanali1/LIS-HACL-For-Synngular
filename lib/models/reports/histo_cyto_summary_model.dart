class HistoCytoSummaryModel {
  List<GetHistocytesSummeryList>? getHistocytesSummeryList;
  String? message;
  int? statusCode;

  HistoCytoSummaryModel(
      {this.getHistocytesSummeryList, this.message, this.statusCode});

  HistoCytoSummaryModel.fromJson(Map<String, dynamic> json) {
    if (json['getHistocytesSummeryList'] != null) {
      getHistocytesSummeryList = <GetHistocytesSummeryList>[];
      json['getHistocytesSummeryList'].forEach((v) {
        getHistocytesSummeryList!.add(GetHistocytesSummeryList.fromJson(v));
      });
    }
    message = json['message'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (getHistocytesSummeryList != null) {
      data['getHistocytesSummeryList'] =
          getHistocytesSummeryList!.map((v) => v.toJson()).toList();
    }
    data['message'] = message;
    data['statusCode'] = statusCode;
    return data;
  }
}

class GetHistocytesSummeryList {
  String? centerName;
  String? testName;
  int? testTotalCount;
  int? totalNoOfSlide;

  GetHistocytesSummeryList(
      {this.centerName,
      this.testName,
      this.testTotalCount,
      this.totalNoOfSlide});

  GetHistocytesSummeryList.fromJson(Map<String, dynamic> json) {
    centerName = json['centerName'];
    testName = json['testName'];
    testTotalCount = json['testTotalCount'];
    totalNoOfSlide = json['totalNoOfSlide'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['centerName'] = centerName;
    data['testName'] = testName;
    data['testTotalCount'] = testTotalCount;
    data['totalNoOfSlide'] = totalNoOfSlide;
    return data;
  }
}
