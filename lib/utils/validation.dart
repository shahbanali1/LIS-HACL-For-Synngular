import 'package:flutter/material.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';

class Validation {
  Validation._privateConstructor();
  static final Validation instance = Validation._privateConstructor();

  bool isvalidEmail(String email) {
    return RegExp(LisString.emailIdReged).hasMatch(email);
  }

  bool isValidPassword(String password) {
    if (password.length > 5) {
      return true;
    }
    return false;
  }

  bool isValidMobileNumber(String mobileNumber) {
    return RegExp(LisString.mobileNumberRegex).hasMatch(mobileNumber);
  }

  bool isValidOTP(String otp) {
    return RegExp(LisString.otpRegex).hasMatch(otp);
  }

  showSnackBar(BuildContext context, String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SnackBar snackBar = SnackBar(content: Text(message));
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    });
  }
}
