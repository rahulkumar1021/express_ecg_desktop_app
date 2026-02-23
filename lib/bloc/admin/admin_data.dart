import 'package:flutter_base_architecture_plugin/core/screen_state.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../service/hive/model/user_data_hive.dart';

part 'admin_data.g.dart';

abstract class AdminData implements Built<AdminData, AdminDataBuilder> {
  factory AdminData([void Function(AdminDataBuilder) updates]) = _$AdminData;

  AdminData._();

  ScreenState get state;

  String? get errorMessage;

  List<UserDataHive> get users;

  bool get isLoading;
}

abstract class AdminEvent {}

class LoadUsersEvent extends AdminEvent {}

class DeleteUserEvent extends AdminEvent {
  final String email;

  DeleteUserEvent({required this.email});
}

class CreateUserTapEvent extends AdminEvent {}

class ChangeAdminPasswordEvent extends AdminEvent {
  final String currentPassword;
  final String newPassword;

  ChangeAdminPasswordEvent({
    required this.currentPassword,
    required this.newPassword,
  });
}

class AdminSignOutEvent extends AdminEvent {}

class UpdateUserPasswordEvent extends AdminEvent {
  final String email;
  final String newPassword;

  UpdateUserPasswordEvent({required this.email, required this.newPassword});
}

class UpdateAdminState extends AdminEvent {
  final AdminData state;

  UpdateAdminState(this.state);
}
