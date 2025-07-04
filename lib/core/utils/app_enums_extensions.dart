import 'package:flutter/material.dart';

import '../../localization/app_localization.dart';
import 'enum.dart';
import 'images.dart';

extension SharedPreferenceStoreExtractor on SharedPreferenceStore {
  String get preferenceKey => name;

  Type get getRuntimeType {
    switch (this) {
      case SharedPreferenceStore.IS_USER_LOGIN_STATUS:
        return bool;
      case SharedPreferenceStore.USER_INFO:
      case SharedPreferenceStore.CARE_PROVIDER:
        return String;
    }
  }
}

extension ImageIcon on TextFieldSuffixIconType {
  static String _imageIcon(TextFieldSuffixIconType val) {
    switch (val) {
      case TextFieldSuffixIconType.cancel:
        return Images.cancel;
      case TextFieldSuffixIconType.showObscureText:
        return Images.showObscureText;
      case TextFieldSuffixIconType.hideObscureText:
        return Images.hideObscureText;
    }
  }

  String get imageIcon => _imageIcon(this);
}

extension LoginTextFieldEnumExtention on LoginTextFieldEnum {
  String get labelText {
    switch (this) {
      case LoginTextFieldEnum.userName:
        return AppLocalization.currentLocalization().username;
      case LoginTextFieldEnum.password:
        return AppLocalization.currentLocalization().password;
    }
  }

  TextInputAction get textInputAction {
    switch (this) {
      case LoginTextFieldEnum.userName:
        return TextInputAction.next;
      case LoginTextFieldEnum.password:
        return TextInputAction.done;
    }
  }

  bool get obscureText {
    switch (this) {
      case LoginTextFieldEnum.userName:
        return false;
      case LoginTextFieldEnum.password:
        return true;
    }
  }

  TextFieldSuffixIconType? get textFieldSuffixIconType {
    switch (this) {
      case LoginTextFieldEnum.password:
        return TextFieldSuffixIconType.showObscureText;
      default:
        return null;
    }
  }
}
