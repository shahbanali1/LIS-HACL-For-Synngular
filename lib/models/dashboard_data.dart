import 'dart:collection';
import 'dart:ui';

import 'package:lis_desktop_app/constant/lis_color.dart';

class DashBoardData {
  double totalPatients = 0;
  double totalTests = 0;
  double approvedTests = 0;
  double notPerformedTests = 0;
  double performedTests = 0;
  double analyserTests = 0;
  int fromDate = 0;
  int toDate = 0;
  HashMap<String, double> analyserInfo = HashMap<String, double>();

  Color totalPatientsColors = const Color.fromARGB(106, 180, 209, 250);
  Color totalTestsColors = LisColor.unknownColor;
  Color approvedTestsColors = LisColor.successColor;
  Color notPerformedTestsColors = const Color.fromARGB(255, 148, 49, 38);
  Color performedTestsColors = LisColor.infoColor;
  Color analyserTestsColors = const Color.fromARGB(200, 57, 199, 171);
  Color manualTestsColors = const Color.fromARGB(255, 156, 100, 12);
}
