import 'package:flutter/material.dart' as material;
import 'package:flutter_base_architecture_plugin/core/screen_state.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../core/utils/enum.dart';

part 'signup_data.g.dart';

abstract class SignUpData implements Built<SignUpData, SignUpDataBuilder> {
  factory SignUpData([void Function(SignUpDataBuilder) updates]) = _$SignUpData;

  SignUpData._();

  ScreenState get state;

  String? get errorMessage;

  material.TextEditingController get userNameController;

  material.TextEditingController get passwordController;

  bool? get isLoginButtonLoading;

  String get isUserNameError;

  String get isPasswordError;
}

abstract class SignUpEvent {}

class SignUpTapEvent extends SignUpEvent {}

class TextChangeEvent extends SignUpEvent {
  final LoginTextFieldEnum loginTextFieldEnum;
  final String text;

  TextChangeEvent({required this.text, required this.loginTextFieldEnum});
}

class UpdateSignUpState extends SignUpEvent {
  final SignUpData state;

  UpdateSignUpState(this.state);
}
