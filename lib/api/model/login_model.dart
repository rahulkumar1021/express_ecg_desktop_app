import 'dart:convert';

LoginModel loginModelFromJson(String str) =>
    LoginModel.fromJson(json.decode(str));

String loginModelToJson(LoginModel data) => json.encode(data.toJson());

class LoginModel {
  LoginModel({this.jsonResponse});

  LoginModel.fromUserData(UserData userData) {
    jsonResponse = [userData];
  }

  LoginModel.fromJson(dynamic json) {
    if (json['JsonResponse'] != null) {
      jsonResponse = [];
      json['JsonResponse'].forEach((v) {
        jsonResponse?.add(UserData.fromJson(v));
      });
    }
  }

  List<UserData>? jsonResponse;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (jsonResponse != null) {
      map['JsonResponse'] = jsonResponse?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

UserData jsonResponseFromJson(String str) =>
    UserData.fromJson(json.decode(str));

String jsonResponseToJson(UserData data) => json.encode(data.toJson());

class UserData {
  String? status;
  String? loginID;
  String? careProviderID;
  String? userName;
  String? utidp;
  String? mobileNo;
  String? transactionMethod;
  String? selectedDevice;
  String? uName;
  String? password;
  String? darkMode;

  UserData({
    this.status,
    this.loginID,
    this.uName,
    this.password,
    this.careProviderID,
    this.userName,
    this.utidp,
    this.mobileNo,
    this.transactionMethod,
    this.selectedDevice,
    this.darkMode,
  });

  UserData.fromJson(dynamic json) {
    status = json['status'].toString();
    loginID = json['loginID'].toString();
    careProviderID = json['careProviderID'].toString();
    userName = json['UserName'].toString();
    utidp = json['UTIDP'].toString();
    mobileNo = json['mobileNo'].toString();
    transactionMethod = json['TransactionMethod'].toString();
    selectedDevice = json['selectedDevice'].toString();
    uName = json['uName'];
    password = json['password'];
    darkMode = json['darkMode'];
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    map['loginID'] = loginID;
    map['careProviderID'] = careProviderID;
    map['UserName'] = userName;
    map['UTIDP'] = utidp;
    map['mobileNo'] = mobileNo;
    map['TransactionMethod'] = transactionMethod;
    map['selectedDevice'] = selectedDevice;
    map['uName'] = uName;
    map['password'] = password;
    map['darkMode'] = darkMode;
    return map;
  }
}
