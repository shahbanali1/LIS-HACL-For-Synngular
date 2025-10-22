import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/test_help_value.dart';

class HelpValueListScreen extends StatefulWidget {
  final List<TestHelpValue> helpValues;
  final String title;
  const HelpValueListScreen(
      {super.key, required this.helpValues, required this.title});

  @override
  State<HelpValueListScreen> createState() => _HelpValueListScreenState();
}

class _HelpValueListScreenState extends State<HelpValueListScreen> {
  List<TestHelpValue> filteredValues = [];
  final TextEditingController _searchTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredValues = widget.helpValues;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "Help Value For: ${widget.title}",
                  style: const TextStyle(color: Colors.white),
                ),
                const Spacer(),
                IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.red,
                    ))
              ],
            ),
            const Divider(
              color: Colors.white38,
            ),
            TextField(
              onChanged: ((value) {
                _filterValues(value);
              }),
              controller: _searchTextController,
              textAlignVertical: TextAlignVertical.center,
              cursorColor: Colors.white,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                isDense: true,
                isCollapsed: true,
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.white60,
                ),
                suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _searchTextController.clear();
                        _filterValues("");
                      });
                    },
                    icon: const Icon(
                      Icons.clear,
                      color: Colors.white60,
                    )),
                hintText: "Search or enter new value",
                hintStyle: const TextStyle(color: Colors.white60),
                enabledBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20.0)),
                  borderSide: BorderSide(
                    color: Colors.white60,
                  ),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  borderSide: BorderSide(
                    color: Colors.blueAccent,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  return ListTile(
                    onTap: (() {
                      Navigator.pop(context, filteredValues[index].helpValue);
                    }),
                    mouseCursor: SystemMouseCursors.click,
                    title: Text(
                      filteredValues[index].helpValue!,
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                    ),
                  );
                },
                itemCount: filteredValues.length,
              ),
            ),
            Row(
              children: [
                ElevatedButton(
                    style: LisStyles.cancelButtonStyle,
                    onPressed: () {
                      Navigator.pop(context, null);
                    },
                    child: const Text("CLEAR")),
                const Spacer(),
                ElevatedButton(
                    style: LisStyles.submitButtonStyleGreen,
                    onPressed: () {
                      String? text = _searchTextController.text;
                      if (text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select or enter new value'),
                          ),
                        );
                      } else {
                        Navigator.pop(context, text);
                      }
                    },
                    child: const Text("OK")),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _filterValues(String value) {
    if (value.isEmpty) {
      filteredValues = widget.helpValues;
    } else {
      filteredValues = widget.helpValues
          .where((element) =>
              element.helpValue!.toLowerCase().contains(value.toLowerCase()))
          .toList();
    }

    setState(() {});
  }
}
