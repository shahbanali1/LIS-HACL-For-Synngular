import 'package:hive_flutter/hive_flutter.dart';
import 'package:lis_desktop_app/storage/storage_defs.dart';

class SharedPreferenceData {
  static final SharedPreferenceData _singleton =
      SharedPreferenceData._internal();
  final Box storageBox = Hive.box(StorageDefs.appSettings);

  factory SharedPreferenceData() {
    return _singleton;
  }

  SharedPreferenceData._internal();

  void setLoggedIn(bool status) {
    storageBox.put(StorageDefs.fieldIsUserLoggedIn, status);
  }

  bool isLoggedIn() {
    return storageBox.get(StorageDefs.fieldIsUserLoggedIn, defaultValue: false);
  }

  void setUserToken(String token) {
    storageBox.put(StorageDefs.fieldUserToken, token);
  }

  String getUserToken() {
    return storageBox.get(StorageDefs.fieldUserToken, defaultValue: "");
  }

  void setUserID(String userId) {
    storageBox.put(StorageDefs.fieldUserId, userId);
  }

  getUserId() {
    return storageBox.get(StorageDefs.fieldUserId, defaultValue: "");
  }

  void setUserRole(String userRole) {
    storageBox.put(StorageDefs.fieldUserRole, userRole);
  }

  String getUserRole() {
    return storageBox.get(StorageDefs.fieldUserRole, defaultValue: "");
  }

  void setUserGroup(String userGroup) async {
    storageBox.put(StorageDefs.fieldUserGroup, userGroup);
  }

  String getUserGroup() {
    return storageBox.get(StorageDefs.fieldUserGroup, defaultValue: "");
  }

  void setUserGroupId(String groupId) async {
    return storageBox.put(StorageDefs.fieldGroupId, groupId);
  }

  String getUserGroupId() {
    return storageBox.get(StorageDefs.fieldGroupId, defaultValue: "");
  }

  void setCenterId(String centerId) async {
    return storageBox.put(StorageDefs.fieldCenterId, centerId);
  }

  String getCenterID() {
    return storageBox.get(StorageDefs.fieldCenterId, defaultValue: "");
  }

  void setRoleCode(int roleCode) async {
    return storageBox.put(StorageDefs.fieldRoleCode, roleCode);
  }

  int getRoleCode() {
    return storageBox.get(StorageDefs.fieldRoleCode, defaultValue: 0);
  }

  void setCenterName(String centerName) async {
    return storageBox.put(StorageDefs.fieldCenterName, centerName);
  }

  String getCenterName() {
    return storageBox.get(StorageDefs.fieldCenterName, defaultValue: "");
  }

  void setUserFirstName(String firstName) async {
    return storageBox.put(StorageDefs.fieldUserFirstName, firstName);
  }

  String getUserFirstName() {
    return storageBox.get(StorageDefs.fieldUserFirstName, defaultValue: "");
  }

  void setUserLastName(String lastName) async {
    return storageBox.put(StorageDefs.fieldUserLastName, lastName);
  }

  String getUserLastName() {
    return storageBox.get(StorageDefs.fieldUserLastName, defaultValue: "");
  }

  void setBookingFromDate(int bookingFromDate) async {
    return storageBox.put(StorageDefs.fieldBookingFromDate, bookingFromDate);
  }

  int getBookingFromDate() {
    return storageBox.get(StorageDefs.fieldBookingFromDate, defaultValue: 0);
  }

  void setBookingToDate(int bookingToDate) async {
    return storageBox.put(StorageDefs.fieldBookingToDate, bookingToDate);
  }

  int getBookingToDate() {
    return storageBox.get(StorageDefs.fieldBookingToDate, defaultValue: 0);
  }

  void setDepartment(String department) async {
    return storageBox.put(StorageDefs.fieldUserDepartment, department);
  }

  String getDepartment() {
    return storageBox.get(StorageDefs.fieldUserDepartment, defaultValue: "");
  }

  void setUserType(int userType) async {
    return storageBox.put(StorageDefs.fieldUserType, userType);
  }

  int getUserType() {
    return storageBox.get(StorageDefs.fieldUserType, defaultValue: 0);
  }

  String getDailyIncrementedPatientId() {
    String day = DateTime.now().day.toString().padLeft(2, "0");
    String month = DateTime.now().month.toString().padLeft(2, "0");
    String year = DateTime.now().year.toString();
    year = year.substring(year.length - 2);
    String daySaved = storageBox.get("counterDay", defaultValue: day);

    if (day != daySaved) {
      storageBox.put("bookingCounter", 0);
      storageBox.put("counterDay", day);
      return "5$year$month${day}1";
    } else {
      int counter = storageBox.get("bookingCounter", defaultValue: 0) + 1;
      return "5$year$month$day$counter";
    }
  }

  void increaseDailyIncrementedPatientId() {
    String day = DateTime.now().day.toString().padLeft(2, "0");

    int counter = storageBox.get("bookingCounter", defaultValue: 0) + 1;
    storageBox.put("bookingCounter", counter);
    storageBox.put("counterDay", day);
  }
}
