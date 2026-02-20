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

  /// Inline error shown beneath the password field.
  String get passwordError;

  /// True while the validation is running.
  bool get isLoading;
}

// ── Events ────────────────────────────────────────────────────────────────────

abstract class AdminAuthEvent {}

class AdminAuthPasswordChangedEvent extends AdminAuthEvent {
  final String text;
  AdminAuthPasswordChangedEvent({required this.text});
}

class AdminAuthSubmitEvent extends AdminAuthEvent {}

class UpdateAdminAuthState extends AdminAuthEvent {
  final AdminAuthData state;
  UpdateAdminAuthState(this.state);
}
