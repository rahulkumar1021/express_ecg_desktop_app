import 'package:flutter/material.dart';

abstract class AppColors {
  static bool isLightTheme = true;

  static const Color primaryBlue1 = Color(0xFF254D99);
  static const Color primaryBlue2 = Color(0xFF549DD6);
  static const Color primaryBlue3 = Color(0xFFF1F5FF);
  static const Color secondaryBlue1 = Color(0xFFE9EDF5);
  static const Color secondaryGrey3 = Color(0xFF656565);
  static const Color secondaryGrey2 = Color(0xFFCCCCCC);
  static const Color secondaryGrey1 = Color(0xFFEDEDED);
  static const Color grey = Color(0xFFF5F5F5);
  static const Color greyShade = Color(0xFFE0E0E0);
  static const Color blueGrey = Color(0xFFCFD8DC);
  static const Color white = Color(0xFFFFFFFF);
  static const boxShadowColor = Color(0x14000000);
  static const Color greyShadeBackground = Color(0xFFFAFAFA);
  static const Color yellowShade = Color(0xFFFFEFD5);
  static const Color orange = Color(0xFFFF9800);
  static const Color orangeShade = Color(0xFFFFF3E0);
  static const Color green = Color(0xFF4CAF50);
  static const Color greenShade = Color(0xFFE8F5E9);
  static const textBoxTitleColor = Color(0x80818181);
  static const registeredPatientContainerColor = Color(0xFFDAE1EE);
  static const registeredPatientTextColor = Color(0xFF666666);
  static const artemLogo = Color(0xFF0405d5);

  static const Color red = Color(0xFFFF0000);
  static const Color pinkShade = Color(0xFFFDE3E3);
  static const Color blue = Color(0xFF2196F3);
  static const Color redShade = Color(0xFFFFCDD2);
  static const Color blueShade = Color(0xFFBBDEFB);
  static const Color purpleShade = Color(0xFFE1BEE7);
  static const Color purple = Color(0xFF9C27BD);
  static const Color lightCyan = Color(0xFFCBE2F5);
  static const Color lightGreen = Color(0xFFDDF5E7);
  static const Color lightRed = Color(0xFFF8B8B8);
  static const dismissibleBar = Color(0xFFE0E0E0);
  static const Color hintTextColor = Color(0xFF656565);

  static const Color checkBoxColor = Color(0xFF1C1C1C);
  static const black = Color(0xFF000000);
  static const transparent = Colors.transparent;
  static const dividerColor = Color(0xFFD6D6D6);
  static const titleText = Color(0xFF9A9A9A);

  static Color get regularTextColor => isLightTheme ? checkBoxColor : white;

  static const Color borderColor = Color(0xFFBDBDBD);

  static Color get backgroundColor =>
      isLightTheme ? white : const Color(0x00ededed);

  static Color get appBarTextColor => isLightTheme ? primaryBlue1 : white;
  static Color get loginPageBackgroundColor =>
      isLightTheme ? const Color(0xFF254D99) : const Color(0xFF0F0F0F);
  static Color get loginPageLoginTextColor =>
      isLightTheme ? const Color(0xFF254D99) : const Color(0xFF549DD6);
  static Color get shapeDecorationContainerColor =>
      isLightTheme ? Colors.white : const Color(0xFF1E1E1E);
  static Color get radioItemSelectionColor =>
      isLightTheme ? const Color(0xFF254D99) : const Color(0xFFBDBDBD);
  static Color get registerPatientContainerColor =>
      isLightTheme ? const Color(0xFF549DD6) : const Color(0xFF343434);
  static Color get homeScreenText =>
      isLightTheme ? Colors.white : const Color(0xFFCECECE);

  static Color get textFieldColor =>
      isLightTheme ? Colors.white : const Color(0xFF343434);
}
