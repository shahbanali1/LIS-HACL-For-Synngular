import 'package:event_bus_plus/event_bus_plus.dart';

class EB {
  static final EB _singleton = EB._internal();
  EB._internal();

  IEventBus eventBus = EventBus();

  factory EB() {
    return _singleton;
  }
}
