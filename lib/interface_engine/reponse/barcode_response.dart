import 'package:lis_desktop_app/interface_engine/reponse/http_base_response.dart';

class InterfaceBarcodeDetailResponse extends HttpBaseResponse {
  String? barcode;
  String? firstName;
  String? lastName;
  String? gender;
  List<String>? testCodes;
  String? sampleTye;
  String? actionCode;

  InterfaceBarcodeDetailResponse(
      {this.barcode,
      this.firstName,
      this.lastName,
      this.gender,
      this.testCodes,
      this.sampleTye,
      this.actionCode});

  InterfaceBarcodeDetailResponse.fromJson(Map<String, dynamic> json) {
    barcode = json['barcode'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    gender = json['gender'];
    testCodes = json['testCodes'];
    sampleTye = json['sampleTye'];
    actionCode = json['actionCode'];
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['barcode'] = barcode;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['gender'] = gender;
    data['testCodes'] = testCodes;
    data['sampleTye'] = sampleTye;
    data['actionCode'] = actionCode;
    data['code'] = code;
    data['message'] = message;
    return data;
  }
}
