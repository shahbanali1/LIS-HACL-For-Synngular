class UploadCSVFileModel {
  List<String>? failedSampleId;
  String? message;
  List<String>? saveResultSampleId;
  int? statusCode;
  List<String>? successSampleId;

  UploadCSVFileModel(
      {this.failedSampleId,
      this.message,
      this.saveResultSampleId,
      this.statusCode,
      this.successSampleId});

  UploadCSVFileModel.fromJson(Map<String, dynamic> json) {
    failedSampleId = json['failedSampleId'].cast<String>();
    message = json['message'];
    saveResultSampleId = json['saveResultSampleId'].cast<String>();
    statusCode = json['statusCode'];
    successSampleId = json['successSampleId'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['failedSampleId'] = failedSampleId;
    data['message'] = message;
    data['saveResultSampleId'] = saveResultSampleId;
    data['statusCode'] = statusCode;
    data['successSampleId'] = successSampleId;
    return data;
  }
}
