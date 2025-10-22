import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';

class TablePageController extends StatefulWidget {
  const TablePageController(this.controller, {super.key});

  final PaginatorController controller;

  @override
  CustomPagerState createState() => CustomPagerState();
}

class CustomPagerState extends State<TablePageController> {
  static const List<int> _availableSizes = [15, 30];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    // skip this build pass
    if (!widget.controller.isAttached) return const SizedBox();
    return SizedBox(
      height: 40,
      // decoration: BoxDecoration(
      //   color: Colors.grey[850],
      //   borderRadius: BorderRadius.circular(3),
      //   boxShadow: [
      //     BoxShadow(
      //       color: Colors.black.withAlpha(100),
      //       blurRadius: 4,
      //       offset: const Offset(4, 8), // Shadow position
      //     ),
      //   ],
      // ),
      child: Theme(
          data: Theme.of(context).copyWith(
              iconTheme: const IconThemeData(color: Colors.white),
              textTheme:
                  const TextTheme(titleMedium: TextStyle(color: Colors.white))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Rows per page: ",
                  style: TextStyle(color: Colors.white)),
              const SizedBox(
                width: 10,
              ),
              SizedBox(
                width: 75,
                child: DropdownButtonFormField<int>(
                    decoration: LisStyles.dropDownButtonDecoration,
                    style: LisStyles.dropDownButtonTextStyle,
                    iconEnabledColor: Colors.white,
                    isExpanded: true,
                    dropdownColor: LisColor.backgroundColorDark,
                    onChanged: (v) => widget.controller.setRowsPerPage(v!),
                    value:
                        _availableSizes.contains(widget.controller.rowsPerPage)
                            ? widget.controller.rowsPerPage
                            : _availableSizes[0],
                    items: _availableSizes
                        .map((s) => DropdownMenuItem<int>(
                              value: s,
                              child: Text(s.toString()),
                            ))
                        .toList()),
              ),
              const SizedBox(
                width: 50,
              ),
              IconButton(
                  onPressed: () => widget.controller.goToFirstPage(),
                  icon: const Icon(Icons.skip_previous)),
              IconButton(
                  onPressed: () => widget.controller.goToPreviousPage(),
                  icon: const Icon(Icons.chevron_left_sharp)),
              Text(
                widget.controller.isAttached
                    ? 'Page: ${1 + ((widget.controller.currentRowIndex + 1) / widget.controller.rowsPerPage).floor()} of '
                        '${(widget.controller.rowCount / widget.controller.rowsPerPage).ceil()}'
                    : 'Page: x of y',
                style: const TextStyle(color: Colors.white),
              ),
              IconButton(
                  onPressed: () => widget.controller.goToNextPage(),
                  icon: const Icon(Icons.chevron_right_sharp)),
              IconButton(
                  onPressed: () => widget.controller.goToLastPage(),
                  icon: const Icon(Icons.skip_next))
            ],
          )),
    );
  }
}
