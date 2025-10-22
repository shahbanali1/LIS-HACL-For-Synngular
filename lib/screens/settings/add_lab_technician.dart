import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lis_desktop_app/constant/lis_color.dart';
import 'package:lis_desktop_app/constant/lis_constants.dart';
import 'package:lis_desktop_app/constant/lis_dimens.dart';
import 'package:lis_desktop_app/constant/lis_string.dart';
import 'package:lis_desktop_app/constant/lis_styles.dart';
import 'package:lis_desktop_app/models/lab_technician_models/lab_technician_department_model.dart';
import 'package:lis_desktop_app/network/api_manager.dart';
import 'package:lis_desktop_app/storage/shared_preference_data.dart';
import 'package:lis_desktop_app/utils/common_functions.dart';

class AddLabTechnicianScreen extends StatefulWidget {
  const AddLabTechnicianScreen({super.key});

  @override
  State<AddLabTechnicianScreen> createState() => _AddLabTechnicianScreenState();
}

class _AddLabTechnicianScreenState extends State<AddLabTechnicianScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  late Future<LabTechnicianDepartmentModel> getDepartmentList;

  DepartmentNameList? _selectedDepartment;

  String _selectedGender = "Male";
  String dobDate = "DOB";
  DateTime? dobDateLong;

  @override
  void initState() {
    super.initState();
    getDefaultDOBFromDate();
    getDepartmentFromAPI();
  }

  void getDefaultDOBFromDate() {
    DateTime today = DateTime.now();
    DateTime dob18YearsAgo = DateTime(today.year - 18, today.month, today.day);

    // Format the DOB as "day - month - year"
    dobDate =
        "${dob18YearsAgo.day} - ${dob18YearsAgo.month} - ${dob18YearsAgo.year}";
    dobDateLong = dob18YearsAgo;
  }

  void getDepartmentFromAPI() {
    getDepartmentList = APIManager().getLabTechnitianDepartmendsAPICall();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LisColor.backgroundColorDark,
      body: Container(
        decoration: const BoxDecoration(
          color: LisColor.backgroundColorLight,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    const Text(
                      "Add Lab Technician",
                      style: TextStyle(color: Colors.white),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      icon: const Icon(
                        Icons.close,
                        color: LisColor.colorRed,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(
                height: .1,
                color: Colors.white30,
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getTextFieldWidget("First Name",
                      controller: _firstNameController, width: 255),
                  const SizedBox(
                    width: 20,
                  ),
                  getTextFieldWidget("Last Name",
                      controller: _lastNameController, width: 255),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  widgeGetGenderDropDown(),
                  const SizedBox(
                    width: 20,
                  ),
                  getDOBWidget(),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getTextFieldWidget("Mobile No",
                      controller: _mobileController, width: 255),
                  const SizedBox(
                    width: 20,
                  ),
                  getTextFieldWidget("Email Id",
                      controller: _emailController, width: 255),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  widgetGetDepartment(),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getTextFieldWidget("Address",
                      controller: _addressController, width: 530),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  getTextFieldWidget("Password",
                      controller: _passwordController, width: 255),
                  const SizedBox(
                    width: 20,
                  ),
                  getTextFieldWidget("Confirm Password",
                      controller: _confirmPasswordController, width: 255),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 40,
                    child: ElevatedButton(
                      style: LisStyles.cancelButtonStyle,
                      child: const Text(
                        'CANCEL',
                        style: TextStyle(color: LisColor.colorWhite),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 50,
                  ),
                  Visibility(
                    visible: SharedPreferenceData().getRoleCode() ==
                        LisConstants.admin,
                    child: SizedBox(
                      width: 200,
                      height: 40,
                      child: ElevatedButton(
                        style: LisStyles.submitButtonStyle,
                        child: const Text(
                          'SAVE',
                          style: TextStyle(color: LisColor.colorWhite),
                        ),
                        onPressed: () {
                          save();
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget getDOBWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Date of Birth",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 4,
        ),
        SizedBox(
          width: 255,
          height: 40,
          child: ElevatedButton.icon(
            icon: const Icon(
              Icons.calendar_month,
              color: Colors.white,
            ),
            label: Text(dobDate),
            onPressed: () {
              showDatePicker(
                context: context,
                initialDate: dobDateLong ?? DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
                useRootNavigator: false,
              ).then((date) {
                if (date != null) {
                  final fromDateWithoutTime =
                      DateTime(date.year, date.month, date.day);
                  dobDateLong = fromDateWithoutTime;
                  dobDate = "${date.day} - ${date.month} - ${date.year}";
                  setState(() {});
                }
              });
            },
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.all<Color>(LisColor
                  .backgroundColorDark), // Set your desired background color here
            ),
          ),
        ),
      ],
    );
  }

  Widget widgeGetGenderDropDown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Gender",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          width: 255,
          height: 40,
          child: DropdownButtonFormField<String>(
            value: _selectedGender,
            decoration: LisStyles.dropDownButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            items: Commonfunctions.instance.getGenderList
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: LisStyles.dropDownButtonMenuItemsTextStyle,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedGender = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget widgetGetDepartment() {
    return FutureBuilder(
        future: getDepartmentList,
        builder: ((context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Expanded(
              child: Center(
                  child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(LisColor.secondaryColor),
              )),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Test not found: ${snapshot.error}'));
          } else {
            final data = snapshot.data;
            if (data != null && data.testNameList!.isNotEmpty) {
              if (_selectedDepartment == null ||
                  _selectedDepartment!.crmId.toString().isEmpty) {
                _selectedDepartment = data.testNameList![0];
              }
            }
            return getDepartmentWidget(data!.testNameList!);
          }
        }));
  }

  Widget getDepartmentWidget(List<DepartmentNameList> departmentList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Department",
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          width: 530,
          height: 40,
          child: DropdownButtonFormField<DepartmentNameList>(
            value: _selectedDepartment,
            decoration: LisStyles.dropDownButtonDecoration,
            style: LisStyles.dropDownButtonTextStyle,
            iconEnabledColor: Colors.white,
            isExpanded: true,
            dropdownColor: LisColor.backgroundColorDark,
            items: departmentList.map<DropdownMenuItem<DepartmentNameList>>(
                (DepartmentNameList value) {
              return DropdownMenuItem<DepartmentNameList>(
                value: value,
                child: Text(
                  value.testName.toString(),
                  style: LisStyles.dropDownButtonMenuItemsTextStyle,
                ),
              );
            }).toList(),
            onChanged: (DepartmentNameList? value) {
              setState(() {
                _selectedDepartment = value;
              });
            },
          ),
        ),
      ],
    );
  }

  void save() {
    //validationpp
    if (_firstNameController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter first name");
      return;
    } else if (_lastNameController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter last name");
      return;
    } else if (_selectedGender.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select gender from drop down");
      return;
    } else if (_mobileController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter mobile no");
      return;
    }
    final RegExp mobileRegExp = RegExp(
      r'^[6789]\d{9}$',
      caseSensitive: false,
      multiLine: false,
    );
    if (!mobileRegExp.hasMatch(_mobileController.text.trim())) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter valid mobile number");
      return;
    } else if (_emailController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter email id");
      return;
    }
    final RegExp emailRegExp = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      caseSensitive: false,
      multiLine: false,
    );
    if (!emailRegExp.hasMatch(_emailController.text.trim())) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter valid email");
      return;
    } else if (_selectedDepartment == null ||
        _selectedDepartment!.crmId.toString().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please select department from dropdown");
      return;
    } else if (_addressController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter address");
      return;
    } else if (_passwordController.text.trim().isEmpty) {
      Commonfunctions.instance.showDialogOk(context, "Please enter password");
      return;
    }
    if (_passwordController.text.trim().length < 6 ||
        _passwordController.text.trim().length > 16) {
      Commonfunctions.instance.showDialogOk(
          context, "Password must be between 6 to 16 characters long");
      return;
    } else if (_confirmPasswordController.text.trim().isEmpty) {
      Commonfunctions.instance
          .showDialogOk(context, "Please enter confirm password");
      return;
    } else if (_passwordController.text.trim() !=
        _confirmPasswordController.text.trim()) {
      Commonfunctions.instance.showDialogOk(
          context, "Password and confirm password dose not match");
      return;
    }

//     {
//   "address": "string",
//   "departmentCode": 0,
//   "dob": "string",
//   "emailId": "string",
//   "firstName": "string",
//   "gender": "string",
//   "lastName": "string",
//   "mobileNumber": "string",
//   "password": "string",
//   "userId": "string",
//   "userType": "string"
// }
    Commonfunctions.instance.showLoaderDialog(context, LisString.pleaseWait);
    APIManager()
        .addLabTechnician(
            _addressController.text.trim(),
            _selectedDepartment!.crmId!,
            dobDateLong!.millisecondsSinceEpoch.toString(),
            _emailController.text.trim(),
            _firstNameController.text.trim(),
            _selectedGender,
            _lastNameController.text.trim(),
            _mobileController.text.trim(),
            _passwordController.text.trim(),
            "",
            SharedPreferenceData().getUserType().toString())
        .then((value) {
      Navigator.of(context).pop();
      if (value.statusCode == LisDimens.successCode) {
        Commonfunctions.instance.showDialogOk(
            context, "Lab Technician Added successfully", onOkClick: () {
          Navigator.of(context).pop(true);
        });
      } else if (value.statusCode == 2) {
        Commonfunctions.instance.showDialogOk(context, value.message.toString(),
            onOkClick: () {
          Navigator.of(context).pop(false);
        });
      } else {
        Commonfunctions.instance.showDialogOk(
            context, "Unable to add Lab Technician please try again later",
            onOkClick: () {
          Navigator.of(context).pop(false);
        });
      }
    }).catchError((error) {
      Navigator.of(context).pop(false);
      Commonfunctions.instance.showDialogOk(context,
          "Unable to add Lab Technician. Please try again. Contact system administrator if the issue persist");
    }).onError((error, stackTrace) {
      Navigator.of(context).pop(false);
      Commonfunctions.instance.showDialogOk(context,
          "Unable to add Lab Technician. Please try again. Contact system administrator if the issue persist.\n\n$error");
    });
  }

  Widget getDropDownFieldWidget(String label,
      {String selectedValue = "",
      required List<String> suggestions,
      String? hintText,
      double? width = 255,
      Function(String)? onSelected}) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(
            height: 5,
          ),
          Autocomplete<String>(
            initialValue: TextEditingValue(text: selectedValue),
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
              return TextField(
                focusNode: focusNode,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                controller: textEditingController,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle:
                      const TextStyle(color: Colors.white38, fontSize: 12),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white10,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(15),
                ),
              );
            },
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text == '') {
                return const Iterable<String>.empty();
              }
              return suggestions.where((String option) {
                return option
                    .toString()
                    .toLowerCase()
                    .contains(textEditingValue.text.toLowerCase());
              });
            },
            onSelected: onSelected,
          ),
        ],
      ),
    );
  }

  Widget getTextFieldWidget(String label,
      {TextEditingController? controller,
      double? width,
      TextInputType? textInputType,
      List<TextInputFormatter>? textInputFormatter}) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(
            height: 5,
          ),
          TextField(
            cursorColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            controller: controller,
            keyboardType: textInputType,
            inputFormatters: textInputFormatter,
            decoration: const InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(10),
                ),
              ),
              filled: true,
              fillColor: Colors.white10,
              isDense: true,
              contentPadding: EdgeInsets.all(15),
            ),
          ),
        ],
      ),
    );
  }
}
