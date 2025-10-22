import 'package:lis_desktop_app/interface_engine/reponse/http_base_response.dart';
import 'package:lis_desktop_app/models/lab_machine.dart';

class MachineListResponse extends HttpBaseResponse {
  List<Analyser> machines = [];

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['code'] = code;
    data['message'] = message;
    data['machines'] = machines;
    return data;
  }
}
