import 'package:event_bus_plus/event_bus_plus.dart';

class EventInterfaceEngineVersion extends AppEvent {
  final String version;

  const EventInterfaceEngineVersion(this.version);

  @override
  List<String?> get props => [version];
}
