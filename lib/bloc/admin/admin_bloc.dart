import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/hive_service.dart';
import '../../service/main_app/user_service.dart';
import 'admin_data.dart';

class AdminBloc extends BaseBloc<AdminEvent, AdminData> {
  AdminBloc(this._hiveService, this._userService) : super(initState) {
    on<LoadUsersEvent>(_loadUsers);
    on<DeleteUserEvent>(_deleteUser);
    on<AdminSignOutEvent>(_signOut);
    on<UpdateUserPasswordEvent>(_updateUserPassword);
    on<ChangeAdminPasswordEvent>(_changeAdminPassword);
    on<UpdateAdminState>((event, emit) => emit(event.state));
  }

  final HiveService _hiveService;
  final UserService _userService;

  HiveService get hiveService => _hiveService;

  String get adminUsername => _hiveService.adminUsername;

  static AdminData get initState => (AdminDataBuilder()
        ..state = ScreenState.loading
        ..users = []
        ..errorMessage = ''
        ..isLoading = false)
      .build();

  Future<void> _loadUsers(_, __) async {
    add(UpdateAdminState(state.rebuild((u) => u..state = ScreenState.loading)));
    try {
      final users = await _hiveService.getAllUsers();
      add(UpdateAdminState(state.rebuild((u) => u
        ..state = ScreenState.content
        ..users = users)));
    } catch (_) {
      add(UpdateAdminState(state.rebuild((u) => u
        ..state = ScreenState.error
        ..errorMessage =
            AppLocalization.currentLocalization().somethingWentWrongToast)));
    }
  }

  Future<void> _changeAdminPassword(ChangeAdminPasswordEvent event, __) async {
    add(UpdateAdminState(state.rebuild((u) => u..isLoading = true)));

    final success = await _hiveService.changeAdminPassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );

    add(UpdateAdminState(state.rebuild((u) => u..isLoading = false)));

    dispatchViewEvent(
      DisplayMessage(
        message: success
            ? AppLocalization.currentLocalization().adminPasswordChangeSuccess
            : AppLocalization.currentLocalization().adminPasswordChangeSuccess,
        type: DisplayMessageType.toast,
      ),
    );
  }

  Future<void> _updateUserPassword(UpdateUserPasswordEvent event, __) async {
    add(UpdateAdminState(state.rebuild((u) => u..isLoading = true)));
    final success = await _hiveService.updateUserPassword(
      email: event.email,
      newPassword: event.newPassword,
    );
    add(UpdateAdminState(state.rebuild((u) => u..isLoading = false)));
    dispatchViewEvent(
      DisplayMessage(
        message: success
            ? AppLocalization.currentLocalization().passwordUpdateSuccess
            : AppLocalization.currentLocalization().passwordUpdateFail,
        type: DisplayMessageType.toast,
      ),
    );
  }

  Future<void> _deleteUser(DeleteUserEvent event, __) async {
    add(UpdateAdminState(state.rebuild((u) => u..isLoading = true)));
    try {
      final success = await _hiveService.deleteUser(email: event.email);
      final users = await _hiveService.getAllUsers();
      add(UpdateAdminState(state.rebuild((u) => u
        ..isLoading = false
        ..users = users)));

      dispatchViewEvent(
        DisplayMessage(
          message: success
              ? AppLocalization.currentLocalization().userDeleteSuccess
              : AppLocalization.currentLocalization().somethingWentWrongToast,
          type: DisplayMessageType.toast,
        ),
      );
    } catch (_) {
      add(UpdateAdminState(state.rebuild((u) => u..isLoading = false)));
    }
  }

  Future<void> _signOut(_, __) async {
    await _userService.signOut();
    dispatchViewEvent(NavigateScreen(AppRoutes.loginScreen));
  }

  int get userCount => state.users.length;

  bool get isAtLimit => userCount >= kMaxUserLimit;
}
