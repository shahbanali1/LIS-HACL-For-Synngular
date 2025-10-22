import 'package:flutter/material.dart';

class LisColor {
  static const Color primaryColor = Color(0xff000000);
  static const MaterialColor primaryColorMat = MaterialColor(
    0xff000000,
    {
      50: primaryColor,
      100: primaryColor,
      200: primaryColor,
      300: primaryColor,
      400: primaryColor,
      500: primaryColor,
      600: primaryColor,
      700: primaryColor,
      800: primaryColor,
      900: primaryColor,
    },
  );

  static const Color colorWhite = Color(0xffffffff);
  static const Color colorBlack = Color(0xff000000);
  static const Color buttonColor = Color(0xff000000);
  static const Color colorTextField = Color(0xffeeedef);
  static const Color textColor = Color(0xFF575757);
  static const Color colorRed = Color(0xFFCB1A1A);
  static const Color colorScreenBackground = Color(0xFFf3f5f8);
  static const Color backgroundColorDark = Color.fromARGB(255, 23, 32, 42);
  static const Color backgroundColorLight = Color(0x80212F3C);
  static const Color backgroundColorDarkTrans = Color.fromARGB(128, 23, 32, 42);

  static const Color errorColor = Color.fromARGB(255, 192, 57, 43);
  static const Color warningColor = Color.fromARGB(255, 241, 196, 15);
  static const Color infoColor = Color.fromARGB(255, 52, 152, 219);
  static const Color successColor = Color.fromARGB(255, 46, 204, 113);
  static const Color unknownColor = Color.fromARGB(255, 189, 195, 199);

  static const Color secondaryColor = Color.fromARGB(255, 52, 152, 219);
  static const Color activeSwitchBackgroundColor =
      Color.fromARGB(255, 23, 32, 42);

  static const Color fullyAuthorized = Color(0xff004D00);
  static const Color partiallyAuthorized = Color(0xff7F8000);
  // static const Color colorImportantRemark = Color(0xffFF6347);
  static const Color colorImportantRemark = Color.fromARGB(255, 186, 74, 0);

  static Color getColorForType(String type) {
    switch (type) {
      case "I":
        return infoColor;
      case "W":
        return warningColor;
      case "S":
        return successColor;
      case "E":
        return errorColor;
      default:
        return unknownColor;
    }
  }

  static const Color abnormalLow = Color.fromARGB(255, 212, 172, 13);
  static const Color abnormalLowCritical = Color.fromARGB(255, 241, 196, 15);
  static const Color abnormalHigh = Color.fromARGB(255, 203, 67, 53);
  static const Color abnormalHighCritical = Color.fromARGB(255, 176, 58, 46);

  static Color getColorForResultFlag(int flag) {
    switch (flag) {
      case -1:
        return abnormalLow;
      case -2:
        return abnormalLowCritical;
      case 1:
        return abnormalHigh;
      case 2:
        return abnormalHighCritical;
      default:
        return backgroundColorDark;
    }
  }

  static Color getBooleanColor(bool value) {
    if (value) {
      return successColor;
    }
    return errorColor;
  }
}
