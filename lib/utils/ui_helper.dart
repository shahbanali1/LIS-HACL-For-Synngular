import 'package:flutter/material.dart';

class UIHelper {
  static const int infoBarHeight = 75;
  static const int topBottomPadding = 36;

  static getInnerScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height -
        (infoBarHeight + topBottomPadding);
  }
}
