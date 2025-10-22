import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';

class LisStyles {
  static const screenTitleColorBlack = TextStyle(
    color: LisColor.colorBlack,
    fontWeight: FontWeight.w500,
    fontSize: 24,
  );

  static const dropDownButtonTextStyle = TextStyle(
    color: LisColor.colorWhite,
    fontWeight: FontWeight.w400,
    fontSize: 14,
  );

  static const dropDownWhiteButtonDecoration = InputDecoration(
      border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(5.0),
          ),
          borderSide: BorderSide(color: LisColor.colorWhite)),
      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      //filled: true,
      //hintStyle: TextStyle(color: Colors.grey[800]),
      //hintText: "Name",
      fillColor: LisColor.colorWhite);

  static const dropDownButtonMenuItemsTextStyle = TextStyle(
    color: LisColor.colorWhite,
    fontWeight: FontWeight.w400,
    fontSize: 14,
  );

  static const fontWeight500FontSize16 = TextStyle(
      color: LisColor.colorWhite, fontWeight: FontWeight.w500, fontSize: 16);

  static const dropDownButtonDecoration = InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(10.0),
        ),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      //filled: true,
      //hintStyle: TextStyle(color: Colors.grey[800]),
      //hintText: "Name",
      fillColor: LisColor.backgroundColorDark);

  static ButtonStyle submitButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF448AFF),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5), // <-- Radius
    ),
  );

  static ButtonStyle selectButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF273746),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5), // <-- Radius
    ),
  );

  static ButtonStyle submitButtonStyleGreen = ElevatedButton.styleFrom(
    backgroundColor: Colors.green.shade800,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5), // <-- Radius
    ),
  );

  static ButtonStyle cancelButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color.fromARGB(255, 186, 74, 0),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5), // <-- Radius
    ),
  );

  static ButtonStyle selectedButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF448AFF),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5), // <-- Radius
    ),
  );

  static final ButtonStyle unselectedButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.grey,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5), // <-- Radius
    ), // Unselected color
  );
}
