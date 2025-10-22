class LisString {
  static const String validemail = "Please enter valid email";
  static const String invalidPassword = "Invalid Passwrod";
  static const String invalidOTP = "Invalid OTP";
  static const String pleaseWait = "Please wait...";
  static const String machineNameValidationMessage =
      "Please enter machine name";
  static const String machineTypeValidationMessage =
      "Please select machine type";
  static const String machineSerialPortNameValidation =
      "Please enter serial port name";

  static const String ipAddressValidation = "Please enter valid ip address";
  static const String userNameValidation = "Please enter valid username.";

  static const String portNumberValidation = "Please enter valid port name";

  static const String errorMessageOnAPICalledFailed =
      "Something went wrong, Please try again later.";
  static const String noInternet = "Please check your Internet Connection!";
  static const String editMachineMessage =
      "Are you sure? you want to edit machine. With given details";
  static const String messageLogout = "Are you sure? you want to logout.";
  static const String deleteMachineMessage =
      "Are you sure? you want to delete this machine.";

  static const String setFalse = "false";
  static const String setTrue = "true";

  //Default DropDown Value
  static const String defaultConnectionModeValue = "Serial";
  static const String defaultCommunicationTypeValue = "Uni-D";
  static const String defaultParityValue = "None";
  static const String defaultLanTypeValue = "Server";
  static const int defaultBaudRateValue = 9600;
  static const int defaultDataBitsValue = 8;

  //Worklist Text
  static const String totalOPD = "OPD";
  static const String totalIPD = "IPD";
  static const String totalEmergency = "EMERGENCY";

  //regex
  static const String emailIdReged =
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+";
  static const String passwordRegex = r"^.{1,100}$";
  static const String otpRegex = r"^[0-9]\d{5}$";
  static const String mobileNumberRegex = r"^[6-9]\d{9}$";

  static const List<String> bookingType = ["All", "OPD", "IPD", "Emergency"];
}
