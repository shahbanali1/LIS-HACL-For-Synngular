import 'package:event_bus_plus/res/app_event.dart';

class EventBookingDateChange extends AppEvent {
  EventBookingDateChange(int fromDate, int toDate) {
    bookingFromDate = fromDate;
    bookingTodate = toDate;
  }
  late final int bookingFromDate;
  late final int bookingTodate;
  @override
  List<int?> get props {
    return [bookingFromDate, bookingTodate];
  }
}
