import 'package:flutter/material.dart' as material;
import 'package:flutter_base_architecture_plugin/core/screen_state.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

part 'admin_auth_data.g.dart';

abstract class AdminAuthData
    implements Built<AdminAuthData, AdminAuthDataBuilder> {
  factory AdminAuthData([void Function(AdminAuthDataBuilder) updates]) =
      _$AdminAuthData;

  AdminAuthData._();

  ScreenState get state;

  String? get errorMessage;

  material.TextEditingController get passwordController;

  String get passwordError;

  bool get isLoading;

  bool get isSupportKeyVerified;

  String get supportKeyError;

  bool get isResettingPassword;
}

abstract class AdminAuthEvent {}

class AdminAuthPasswordChangedEvent extends AdminAuthEvent {
  final String text;

  AdminAuthPasswordChangedEvent({required this.text});
}

class AdminAuthSubmitEvent extends AdminAuthEvent {}

class AdminAuthVerifySupportKeyEvent extends AdminAuthEvent {
  final String key;

  AdminAuthVerifySupportKeyEvent({required this.key});
}

class AdminAuthSupportKeyChangedEvent extends AdminAuthEvent {}

class AdminAuthResetPasswordEvent extends AdminAuthEvent {
  final String newPassword;
  final String confirmPassword;

  AdminAuthResetPasswordEvent({
    required this.newPassword,
    required this.confirmPassword,
  });
}

class AdminAuthResetForgotPasswordStateEvent extends AdminAuthEvent {}

class UpdateAdminAuthState extends AdminAuthEvent {
  final AdminAuthData state;

  UpdateAdminAuthState(this.state);
}
