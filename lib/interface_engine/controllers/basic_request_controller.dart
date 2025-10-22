import 'dart:convert';

import 'package:lis_desktop_app/event_bus/event_bus.dart';
import 'package:lis_desktop_app/event_bus/event_interface_engine_version.dart';
import 'package:lis_desktop_app/interface_engine/controller_base.dart';
import 'package:lis_desktop_app/interface_engine/reponse/http_base_response.dart';
import 'package:lis_desktop_app/interface_engine/requests/ie_version_request.dart';
import 'package:lis_desktop_app/interface_engine/requests/log_request.dart';
import 'package:lis_desktop_app/interface_engine/requests/publish_serial_ports_request.dart';
import 'package:lis_desktop_app/storage/log_store.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';
import 'package:shelf_plus/shelf_plus.dart';

class BasicRequestController extends InterfaceController {
  Future<Response> handleInterfaceVersionPost(Request request) async {
    IEVersionRequest versionRequest =
        IEVersionRequest.fromJson(await request.body.asJson);
    MemCache().putInCache(
        StorageDefs.fieldInterfaceEngineVersion, versionRequest.version!);
    EB().eventBus.fire(EventInterfaceEngineVersion(versionRequest.version!));
    return Response.ok(jsonEncode(HttpBaseResponse(code: 1, message: "ok")));
  }

  Future<Response> handlePublishSerialPortsPost(Request request) async {
    var body = PublishSerialPortsRequest.fromJson(await request.body.asJson);
    MemCache().setSerialPortNames(body.ports!);
    return Response.ok(jsonEncode(HttpBaseResponse(code: 1, message: "ok")));
  }

  Future<Response> handleLogPost(Request request) async {
    var body = LogRequest.fromJson(await request.body.asJson);
    LogStore().addLog(body.log!, body.head!, type: body.type!);
    return Response.ok(jsonEncode(HttpBaseResponse(code: 1, message: "ok")));
  }
}
