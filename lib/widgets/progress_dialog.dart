import 'package:flutter/material.dart';

class ProgressDialog {
  final BuildContext context;
  late final AlertDialog _dialog;

  ProgressDialog(this.context) {
    _dialog = const AlertDialog(
      content: Row(
        children: [
          CircularProgressIndicator(),
          SizedBox(width: 20),
          Text("Loading..."),
        ],
      ),
    );
  }

  void show() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return _dialog;
      },
    );
  }

  void hide() {
    Navigator.of(context).pop();
  }
}
