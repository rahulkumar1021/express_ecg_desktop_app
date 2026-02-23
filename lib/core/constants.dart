// ignore_for_file: constant_identifier_names, type_annotate_public_apis

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/utils_imports.dart';

import '../localization/en.dart';

var navigatorKey = GlobalKey<NavigatorState>();
NavigatorMiddleware<PageRoute> middleware = NavigatorMiddleware<PageRoute>();
var currentRouteName = '';

abstract class AppConstants {
  static final localizationList = [AppEnglishLocalization()];
  static const kSupportSecretKey = 'STOres@1970#';
  static const apiSuccess = 200;
  static const kSecureUsername = 'k_secure_username';
  static const kSecurePassword = 'k_secure_password';
  static const kSecureRememberMe = 'true';
  static const technicalSupportNumber = '6359693030';
  static const customerSupportNumber = '6359693050';
  static const kPatientDataStatusBox = 'k_patient_data_status_box';
  static const String kUserDataBox = 'user_data_box';
  static const String kAdminDataBox = 'admin_data_box';
  static const calenderViewStartYear = 1947;
  static const ageLimit = 150;
  static const mobileNumberLength = 10;
  static const totalDays = 365;
  static const mpScopeImageLength = 5;
  static const addressLength = 40;
  static const ecgGeneratedGraph = 'ECGGeneratedGraph';
  static const ecgCapturededGraph = 'ECGCapturedGraph';
  static const ecgVendorID = 1155;
}
