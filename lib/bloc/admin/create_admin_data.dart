import 'package:flutter/material.dart' as material;
import 'package:flutter_base_architecture_plugin/core/screen_state.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

part 'create_admin_data.g.dart';

abstract class CreateAdminData
    implements Built<CreateAdminData, CreateAdminDataBuilder> {
  factory CreateAdminData([void Function(CreateAdminDataBuilder) updates]) =
      _$CreateAdminData;

  CreateAdminData._();

  ScreenState get state;

  String? get errorMessage;

  material.TextEditingController get usernameController;

  material.TextEditingController get passwordController;

  material.TextEditingController get confirmPasswordController;

  String get usernameError;

  String get passwordError;

  String get confirmPasswordError;

  bool get isLoading;
}

// ── Events ────────────────────────────────────────────────────────────────────

abstract class CreateAdminEvent {}

class CreateAdminSubmitEvent extends CreateAdminEvent {}

class CreateAdminFieldChangedEvent extends CreateAdminEvent {
  final CreateAdminField field;
  final String text;
  CreateAdminFieldChangedEvent({required this.field, required this.text});
}

class UpdateCreateAdminState extends CreateAdminEvent {
  final CreateAdminData state;
  UpdateCreateAdminState(this.state);
}

enum CreateAdminField { username, password, confirmPassword }
