import 'package:flutter/material.dart' as material;
import 'package:flutter_base_architecture_plugin/core/screen_state.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../core/utils/enum.dart';

part 'login_data.g.dart';

abstract class LoginData implements Built<LoginData, LoginDataBuilder> {
  factory LoginData([void Function(LoginDataBuilder) updates]) = _$LoginData;

  LoginData._();

  ScreenState get state;

  String? get errorMessage;

  material.TextEditingController get userNameController;

  material.TextEditingController get passwordController;

  bool get isButtonLoading;

  String get useNameError;

  String get passwordError;

  @BuiltValueField(wireName: 'is_admin')
  bool get isAdmin;
}

abstract class LoginEvent {}

class InitLoginEvent extends LoginEvent {}

class LoginButtonTapEvent extends LoginEvent {}

class TextChangeEvent extends LoginEvent {
  final LoginTextFieldEnum loginTextFieldEnum;
  final String text;

  TextChangeEvent({required this.text, required this.loginTextFieldEnum});
}

class UpdateLoginState extends LoginEvent {
  final LoginData state;

  UpdateLoginState(this.state);
}
