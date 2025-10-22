import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/event_bus/event_bus.dart';
import 'package:lis_desktop_app/event_bus/event_interface_engine_status.dart';
import 'package:lis_desktop_app/event_bus/event_interface_engine_version.dart';
import 'package:lis_desktop_app/models/dashboard_data.dart';
import 'package:lis_desktop_app/storage/mem_cache.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';
import 'package:lis_desktop_app/utils/ui_helper.dart';
import 'package:mrx_charts/mrx_charts.dart';

class DashboardMainScreen extends StatefulWidget {
  final DashBoardData dashBoardData;
  const DashboardMainScreen({super.key, required this.dashBoardData});

  @override
  State<DashboardMainScreen> createState() => _DashboardMainScreenState();
}

class _DashboardMainScreenState extends State<DashboardMainScreen> {
  String engineVersion = "---";
  String engineStatus = "Unknown";
  Color interfaceEngineStatusColor = LisColor.unknownColor;

  @override
  void initState() {
    super.initState();
    engineVersion =
        MemCache().getFromCache(StorageDefs.fieldInterfaceEngineVersion);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var status = MemCache().getInterfaceEngineStatus();

      _interfaceEngineEvent(status);

      EB()
          .eventBus
          .on<EventInterfaceEngineStatus>()
          .listen(_interfaceEngineEvent);

      EB().eventBus.on<EventInterfaceEngineVersion>().listen((event) {
        if (!mounted) {
          return;
        }
        setState(() {
          engineVersion = event.version;
        });
      });
    });
  }

  _interfaceEngineEvent(EventInterfaceEngineStatus event) {
    if (!mounted) {
      return;
    }
    setState(() {
      String type = event.type;
      engineStatus = event.status;
      interfaceEngineStatusColor = LisColor.getColorForType(type);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18.0, bottom: 18, right: 18),
      child: Container(
        height: UIHelper.getInnerScreenHeight(context),
        decoration: const BoxDecoration(
          color: Color.fromARGB(128, 33, 47, 60),
          borderRadius: BorderRadius.all(
            Radius.circular(32),
          ),
        ),
        // child: ValueListenableBuilder(
        //   valueListenable: PatientStore().getBox().listenable(),
        //   builder: (context, value, child) {
        //     return Padding(
        //       padding: const EdgeInsets.all(28.0),
        //       child: Row(
        //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        //         children: [
        //           SizedBox(
        //             width: 640,
        //             height: 480,
        //             child: Chart(
        //               layers: layers(widget.dashBoardData),
        //             ),
        //           ),
        //           SizedBox(
        //             width: 325,
        //             child: Wrap(
        //               direction: Axis.vertical,
        //               children: legends(widget.dashBoardData),
        //             ),
        //           ),
        //           SizedBox(
        //               width: 45,
        //               height: 480,
        //               child: getVerticalStack(widget.dashBoardData))
        //         ],
        //       ),
        //     );
        //   },
        // ),
      ),
    );
  }

  Widget getVerticalStack(DashBoardData data) {
    return Container(
      width: 45,
      height: 485,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      constraints: const BoxConstraints(
        minHeight: 0,
        maxHeight: 485,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          getStackVertical(
              data.performedTests, data.totalTests, data.performedTestsColors),
          getStackVertical(
              data.approvedTests, data.totalTests, data.approvedTestsColors),
          getStackVertical(data.notPerformedTests, data.totalTests,
              data.notPerformedTestsColors)
        ],
      ),
    );
  }

  Widget getStackVertical(double value, double totalValue, Color color) {
    return Visibility(
      visible: value > 0,
      child: Container(
        width: 45,
        height: getStackHeight(value, totalValue, 480) - 1,
        color: color,
        constraints: const BoxConstraints(
          minHeight: 0,
          maxHeight: 480,
        ),
      ),
    );
  }

  double getStackHeight(double value, double totalValue, double stackHeight) {
    double height = 0;

    var valuePercent = (value / totalValue) * 100;
    height = (valuePercent / 100) * stackHeight;

    return height.roundToDouble();
  }

  String formatDate(int? millisecondsSinceEpoch) {
    if (millisecondsSinceEpoch == null) {
      return "";
    }
    var date = DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);
    var formatter = DateFormat('dd MMM yyyy');
    return formatter.format(date);
  }

  Widget getLegend(String label, Color color) {
    return SizedBox(
      width: 300,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            color: color,
          ),
          const SizedBox(
            width: 5,
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              height: 1.47,
              fontSize: 16.0,
            ),
          )
        ],
      ),
    );
  }

  List<Widget> legends(DashBoardData data) {
    List<Widget> legends = [];

    legends.add(Visibility(
      visible: data.fromDate != 0,
      child: Row(
        children: [
          Text(
            formatDate(
                int.tryParse(data.fromDate.toString().padRight(13, "0"))),
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(
            width: 10,
          ),
          const Text(
            "to",
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(
            width: 10,
          ),
          Text(
            formatDate(int.tryParse(data.toDate.toString().padRight(13, "0"))),
            style: const TextStyle(color: Colors.white),
          )
        ],
      ),
    ));

    legends.add(const SizedBox(
      height: 20,
    ));

    legends.add(getLegend(
        "Total Patients (${data.totalPatients.toStringAsFixed(0)})",
        data.totalPatientsColors));

    legends.add(getLegend("Total Tests (${data.totalTests.toStringAsFixed(0)})",
        data.totalTestsColors));

    legends.add(const SizedBox(
      height: 20,
    ));

    legends.add(getLegend(
        "${"Tests Performed (${(data.performedTests).toStringAsFixed(0)}"})",
        data.performedTestsColors));

    legends.add(getLegend(
        "${"Results Authenticated (${(data.approvedTests).toStringAsFixed(0)}"})",
        data.approvedTestsColors));

    legends.add(getLegend(
        "${"Pending Tests (${(data.notPerformedTests).toStringAsFixed(0)}"})",
        data.notPerformedTestsColors));

    legends.add(const SizedBox(
      height: 20,
    ));

    legends.add(getLegend(
        "${"Manual Tests (${(data.totalTests - data.analyserTests).toStringAsFixed(0)}"})",
        data.manualTestsColors));

    legends.add(getLegend(
        "${"Automated Tests (${(data.analyserTests).toStringAsFixed(0)}"})",
        data.analyserTestsColors));

    return legends;
  }

  List<ChartLayer> layers(DashBoardData dashBoardData) {
    List<ChartLayer> chartLayers = [];
    List<List<ChartGroupPieDataItem>> data = [];

    data.add([
      ChartGroupPieDataItem(
          amount: dashBoardData.totalTests - dashBoardData.analyserTests,
          color: dashBoardData.manualTestsColors,
          label: "Manual Tests"),
      ChartGroupPieDataItem(
          amount: dashBoardData.analyserTests,
          color: dashBoardData.analyserTestsColors,
          label: "Automated Tests")
    ]);

    data.add([
      ChartGroupPieDataItem(
          amount: dashBoardData.approvedTests,
          color: dashBoardData.approvedTestsColors,
          label: "Tests Authorized"),
      ChartGroupPieDataItem(
          amount: dashBoardData.notPerformedTests,
          color: dashBoardData.notPerformedTestsColors,
          label: "Not Performed Tests"),
      ChartGroupPieDataItem(
          amount: dashBoardData.performedTests,
          color: dashBoardData.performedTestsColors,
          label: "Performed Tests")
    ]);

    data.add([
      ChartGroupPieDataItem(
          amount: dashBoardData.totalPatients,
          color: dashBoardData.totalPatientsColors,
          label: "Total Patients"),
      ChartGroupPieDataItem(
          amount: dashBoardData.totalTests,
          color: dashBoardData.totalTestsColors,
          label: "Total Tests")
    ]);

    chartLayers.add(
      ChartGroupPieLayer(
        items: data,
        settings: const ChartGroupPieSettings(
            thickness: 20.0, gapBetweenChartCircles: 50),
      ),
    );

    chartLayers.add(ChartTooltipLayer(
      shape: () => ChartTooltipPieShape<ChartGroupPieDataItem>(
        onTextName: (item) => item.label,
        onTextValue: (item) => item.amount.toStringAsFixed(0),
        radius: 10.0,
        backgroundColor: Colors.white,
        padding: const EdgeInsets.all(12.0),
        nameTextStyle: const TextStyle(
          color: Color.fromARGB(255, 32, 31, 32),
          fontWeight: FontWeight.w700,
          height: 1.47,
          fontSize: 16.0,
        ),
        valueTextStyle: const TextStyle(
          color: Color(0xFF1B0E41),
          fontWeight: FontWeight.w700,
          fontSize: 18.0,
        ),
      ),
    ));

    return chartLayers;
  }
}
