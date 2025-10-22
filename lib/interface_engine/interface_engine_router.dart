import 'package:lis_desktop_app/interface_engine/controllers/basic_request_controller.dart';
import 'package:lis_desktop_app/interface_engine/controllers/machine_controller.dart';
import 'package:shelf_plus/shelf_plus.dart' as shelf;

shelf.Handler interfaceAppServerHandler() {
  var app = shelf.Router().plus;

  app.post("/basic/interfaceVersion",
      BasicRequestController().handleInterfaceVersionPost);

  app.post("/basic/publishSerialPorts",
      BasicRequestController().handlePublishSerialPortsPost);

  app.post("/basic/log", BasicRequestController().handleLogPost);

  app.get("/machine/list", MachineController().handleMachineListGet);

  app.post(
      "/machine/setStatus", MachineController().handleMachineStatusUpdatePost);

  app.post("/machine/barcodeDetails",
      MachineController().handleBarcodeDetailRequestPost);

  app.post("/machine/updateResult",
      MachineController().handleBarcodeResultUpdatePost);

  return app;
}
