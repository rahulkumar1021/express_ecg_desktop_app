import 'package:flutter_base_architecture_plugin/core/screen_state.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../service/hive/model/user_data_hive.dart';

part 'admin_data.g.dart';

abstract class AdminData implements Built<AdminData, AdminDataBuilder> {
  factory AdminData([void Function(AdminDataBuilder) updates]) = _$AdminData;

  AdminData._();

  ScreenState get state;

  String? get errorMessage;

  /// List of all regular users currently stored in Hive.
  List<UserDataHive> get users;

  /// True while a delete or load operation is in progress.
  bool get isLoading;
}

// ── Events ────────────────────────────────────────────────────────────────────

abstract class AdminEvent {}

/// Triggered on screen init and after any mutation.
class LoadUsersEvent extends AdminEvent {}

/// Admin taps the delete icon on a user row.
class DeleteUserEvent extends AdminEvent {
  final String email;
  DeleteUserEvent({required this.email});
}

/// Admin taps "Create New User".
class CreateUserTapEvent extends AdminEvent {}

/// Admin wants to change their own admin password.
class ChangeAdminPasswordEvent extends AdminEvent {
  final String currentPassword;
  final String newPassword;
  ChangeAdminPasswordEvent({
    required this.currentPassword,
    required this.newPassword,
  });
}

/// Admin taps "Sign Out".
class AdminSignOutEvent extends AdminEvent {}

/// Admin wants to view a user's stored password hash
/// Admin wants to change a user's password.
class UpdateUserPasswordEvent extends AdminEvent {
  final String email;
  final String newPassword;
  UpdateUserPasswordEvent({required this.email, required this.newPassword});
}

class UpdateAdminState extends AdminEvent {
  final AdminData state;
  UpdateAdminState(this.state);
}
