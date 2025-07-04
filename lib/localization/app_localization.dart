import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/localization_imports.dart';

abstract class AppLocalization extends BaseLocalization {
  AppLocalization({
    required super.code,
    required super.name,
    super.country,
  });

  static AppLocalization currentLocalization() =>
      Localization.currentLocalization as AppLocalization;

  String get appName;

  String get ecgServiceAtYourDoorStep;

  String get selectEcgDevice;

  String get usbDevice;

  String get bluetoothDevice;

  String get phoneCamera;

  String get rememberMe;

  String get forgotPassword;

  String get login;

  String get password;

  String get username;

  String get userNameEmptyToast;

  String get passwordEmptyToast;

  String get loginSuccessToast;

  String get loginFailedToast;

  String get selectDevice;

  String get ok;

  String get retry;

  String get exitConformation;
}
