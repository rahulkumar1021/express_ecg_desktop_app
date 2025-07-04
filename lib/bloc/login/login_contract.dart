import 'package:flutter/material.dart' as material;
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';

import '../../core/utils/enum.dart';

part 'login_contract.g.dart';

abstract class LoginData implements Built<LoginData, LoginDataBuilder> {
  factory LoginData([void Function(LoginDataBuilder) updates]) = _$LoginData;

  LoginData._();

  ScreenState get state;

  String? get errorMessage;

  String get userName;

  bool get isValidUserName => userName.isNotBlank;

  String get password;

  bool get isValidPassword => password.isNotBlank;

  bool get isLoginButtonLoading;

  bool get rememberMeChecked;

  material.TextEditingController? get userNameTextController;

  material.TextEditingController? get passwordTextController;
}

abstract class LoginEvent {}

class InitLoginEvent extends LoginEvent {}

class LoginButtonTapEvent extends LoginEvent {}

class TextChangeEvent extends LoginEvent {
  final LoginTextFieldEnum textFieldType;
  final String text;

  TextChangeEvent({required this.textFieldType, required this.text});
}

class SetRememberMeStatusEvent extends LoginEvent {}

class CheckRememberMeStatusEvent extends LoginEvent {}

class RememberMeCheckedEvent extends LoginEvent {
  final bool rememberMeChecked;

  RememberMeCheckedEvent({required this.rememberMeChecked});
}

class UpdateLoginStateEvent extends LoginEvent {
  final LoginData state;

  UpdateLoginStateEvent(this.state);
}
