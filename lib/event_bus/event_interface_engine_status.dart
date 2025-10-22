import 'package:event_bus_plus/event_bus_plus.dart';

class EventInterfaceEngineStatus extends AppEvent {
  final String status;
  final String type;

  const EventInterfaceEngineStatus(this.status, {this.type = "W"});

  @override
  List<String?> get props {
    return [status, type.toUpperCase()];
  }
}
