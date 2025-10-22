import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/interface_engine/engine_process.dart';
import 'package:lis_desktop_app/models/master_test_department.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/screens/home_screen.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';
import 'package:lis_desktop_app/utils/validation.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController userNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController otpController = TextEditingController();

  bool isOTPSent = false;
  String token = "";
  String appVersion = "";

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: loginScreenWidget());
  }

  Widget loginScreenWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        Container(
          width: MediaQuery.of(context).size.width * 0.40,
          decoration: const BoxDecoration(color: LisColor.colorWhite),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 110),
              child: isOTPSent ? otpVerifyWidget() : loginViewWidget()),
        ),
        Expanded(
            child: Center(
          child: Image.asset(
            "assets/hacl_logo.png",
            height: 104,
            width: 460,
          ),
        ))
      ],
    );
  }

  validateLoginCredancial(BuildContext context, String fromWhere) {
    if (userNameController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, LisString.userNameValidation);
    } else if (!Validation.instance
        .isValidPassword(passwordController.text.trim())) {
      Commonfunctions.instance.showDialogOk(context, LisString.invalidPassword);
    } else if (fromWhere == "LOG IN") {
      //call API
      callLoginApi(
          userNameController.text.trim(), passwordController.text.trim());
    } else {
      callLoginApiForResendOTP(
          userNameController.text.trim(), passwordController.text.trim());
    }
  }

  callLoginApi(String userName, String password) {
    Commonfunctions.instance.showLoaderDialog(context, LisString.pleaseWait);
    APIManager().loginAPI(userName, password).then((response) async {
      Navigator.of(context).pop();
      if (response.statusCode! == LisDimens.successCode) {
        isOTPSent = true;
        token = response.token!;
        setState(() {});
      } else {
        setState(() {
          isOTPSent = false;
        });
        Commonfunctions.instance.showDialogOk(context, response.message!);
      }
    }).catchError((error) {
      Navigator.of(context).pop();
      setState(() {
        isOTPSent = false;
      });
      Commonfunctions.instance.showDialogOk(context, error.toString());
    });
  }

  callLoginApiForResendOTP(String userName, String password) {
    Commonfunctions.instance.showLoaderDialog(context, LisString.pleaseWait);
    APIManager().loginAPI(userName, password).then((response) async {
      Navigator.of(context).pop();
      if (response.statusCode! == LisDimens.successCode) {
        token = response.token!;
        Commonfunctions.instance.showDialogOk(context, "OTP Sent successfully");
        setState(() {});
      } else {
        setState(() {});
        Commonfunctions.instance.showDialogOk(context, response.message!);
      }
    }).catchError((error) {
      Navigator.of(context).pop();
      setState(() {});
      Commonfunctions.instance.showDialogOk(context, error.toString());
    });
  }

  Future<void> _initPackageInfo() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = info.version;
    });
  }

  otpVerifyApiCall(String otp, String token) {
    Commonfunctions.instance.showLoaderDialog(context, LisString.pleaseWait);
    APIManager().otpVerifyAPI(otp, token, appVersion).then((response) async {
      Navigator.of(context).pop();
      if (response.statusCode! == LisDimens.successCode) {
        SharedPreferenceData().setUserToken(response.token.toString());
        SharedPreferenceData().setUserID(response.userId.toString());
        SharedPreferenceData().setUserRole(response.role.toString());
        SharedPreferenceData().setUserGroup(response.group.toString());
        SharedPreferenceData().setUserGroupId(response.groupId.toString());
        SharedPreferenceData().setCenterId(response.centerId.toString());
        SharedPreferenceData().setRoleCode(response.roleCode!);
        SharedPreferenceData().setCenterName(response.centerName.toString());
        SharedPreferenceData().setUserFirstName(response.firstName.toString());
        SharedPreferenceData().setUserLastName(response.lastName.toString());
        if (response.userType != null &&
            response.userType.toString().isNotEmpty) {
          SharedPreferenceData()
              .setUserType(int.parse(response.userType.toString()));
        } else {
          SharedPreferenceData().setUserType(0);
        }

        final String encodedData =
            MasterTestDepartments.encode(response.masterTestDepartment!);
        SharedPreferenceData().setDepartment(encodedData);
        SharedPreferenceData().setLoggedIn(true);

        navigateToHomeScreen(context);
      } else {
        Commonfunctions.instance
            .showDialogOk(context, response.message.toString());
      }
    }).catchError((error) {
      Navigator.of(context).pop();
      setState(() {
        isOTPSent = false;
      });
      Commonfunctions.instance.showDialogOk(context, error.toString());
    });
  }

  validateOtp(BuildContext context) {
    if (!Validation.instance.isValidOTP(otpController.text.trim())) {
      //Validation.instance.showSnackBar(context, LisString.invalidOTP);
      Commonfunctions.instance.showDialogOk(context, LisString.invalidOTP);
    } else {
      //call API
      otpVerifyApiCall(otpController.text.trim(), token);
    }
  }

  Widget loginViewWidget() {
    return ListView(
      shrinkWrap: true,
      children: <Widget>[
        Container(
            alignment: Alignment.centerLeft,
            child: const Text(
              'Login',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 30),
            )),
        const SizedBox(
          height: 15,
        ),
        TextField(
          controller: userNameController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10), topRight: Radius.circular(10)),
              borderSide: BorderSide.none,
            ),
            labelText: 'Username or email',
            filled: true,
            fillColor: LisColor.colorTextField,
            isDense: true,
            contentPadding: EdgeInsets.all(15),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        TextField(
          obscureText: true,
          controller: passwordController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10)),
              borderSide: BorderSide.none,
            ),
            labelText: 'Password',
            filled: true,
            fillColor: LisColor.colorTextField,
            isDense: true,
            contentPadding: EdgeInsets.all(15),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
        ),
        const SizedBox(
          height: 25,
        ),
        SizedBox(
          height: 40,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LisColor.buttonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // <-- Radius
              ),
            ),
            child: const Text(
              'LOG IN',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              validateLoginCredancial(context, "LOG IN");
            },
          ),
        ),
        const SizedBox(
          height: 25,
        ),
        SizedBox(
          height: 40,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LisColor.colorRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // <-- Radius
              ),
            ),
            child: const Text(
              'EXIT',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              EngineProcess().killEngineProcess();
              exit(0);
            },
          ),
        ),
      ],
    );
  }

  Widget otpVerifyWidget() {
    return ListView(
      shrinkWrap: true,
      children: <Widget>[
        Container(
          alignment: Alignment.centerLeft,
          child: const Text(
            'OTP Verification',
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 30),
          ),
        ),
        Container(
          alignment: Alignment.centerLeft,
          child: const Text(
            'One Time Password is sent to your registered email address and moblile',
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        const SizedBox(
          height: 15,
        ),
        TextField(
          controller: otpController,
          inputFormatters: [
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(10),
              ),
              borderSide: BorderSide.none,
            ),
            labelText: 'OTP',
            filled: true,
            fillColor: LisColor.colorTextField,
            isDense: true,
            contentPadding: EdgeInsets.all(15),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
        ),
        const SizedBox(
          height: 25,
        ),
        SizedBox(
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LisColor.buttonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), // <-- Radius
                ),
              ),
              child: const Text(
                'Verify OTP',
                style: TextStyle(color: LisColor.colorWhite),
              ),
              onPressed: () {
                validateOtp(context);
              },
            )),
        const SizedBox(
          height: 25,
        ),
        SizedBox(
          height: 40,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LisColor.buttonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // <-- Radius
              ),
            ),
            child: const Text(
              'RESEND OTP',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              validateLoginCredancial(context, "RESEND OTP");
            },
          ),
        ),
        const SizedBox(
          height: 25,
        ),
        SizedBox(
          height: 40,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LisColor.colorRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // <-- Radius
              ),
            ),
            child: const Text(
              'EXIT',
              style: TextStyle(color: LisColor.colorWhite),
            ),
            onPressed: () {
              EngineProcess().killEngineProcess();
              exit(0);
            },
          ),
        ),
      ],
    );
  }

  void navigateToHomeScreen(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => const HomeScreen()));
  }
}
