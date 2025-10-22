class DownloadDocumentResponse {
  String? message;
  int? statusCode;
  String? documentData;
  String? documentType;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['statusCode'] = statusCode;
    data['documentData'] = documentData;
    data['documentType'] = documentType;
    return data;
  }

  DownloadDocumentResponse.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    statusCode = json['statusCode'];
    documentData = json['documentData'];
    documentType = json['documentType'];
  }
}
