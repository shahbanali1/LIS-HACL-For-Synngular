import 'package:shelf_plus/shelf_plus.dart';

abstract class InterfaceController {
  Response badRequest(Request request) {
    return Response.badRequest(body: "Method not allowed for ${request.url}");
  }
}
