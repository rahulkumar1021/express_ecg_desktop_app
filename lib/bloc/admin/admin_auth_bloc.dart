import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/hive_service.dart';
import '../../service/main_app/user_service.dart';
import 'admin_auth_data.dart';

class AdminAuthBloc extends BaseBloc<AdminAuthEvent, AdminAuthData> {
  AdminAuthBloc(this._hiveService, this._userService) : super(_initState) {
    on<AdminAuthPasswordChangedEvent>(_onPasswordChanged);
    on<AdminAuthSubmitEvent>(_onSubmit);
    on<UpdateAdminAuthState>((e, emit) => emit(e.state));
  }

  final HiveService _hiveService;
  final UserService _userService;

  static AdminAuthData get _initState => (AdminAuthDataBuilder()
        ..state = ScreenState.content
        ..passwordController = TextEditingController()
        ..passwordError = ''
        ..isLoading = false
        ..errorMessage = '')
      .build();

  void _onPasswordChanged(AdminAuthPasswordChangedEvent _, __) {
    if (state.passwordError.isNotEmpty) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u..passwordError = ''),
      ));
    }
  }

  Future<void> _onSubmit(_, __) async {
    final password = state.passwordController.text;

    if (password.isEmpty) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u
          ..passwordError =
              AppLocalization.currentLocalization().passwordEmptyToast),
      ));
      return;
    }

    add(UpdateAdminAuthState(state.rebuild((u) => u..isLoading = true)));
    await Future.delayed(const Duration(milliseconds: 600));
    final isValid = _hiveService.validateAdminPassword(password);

    if (isValid) {
      await _userService.setIsAdmin(true);
      add(UpdateAdminAuthState(state.rebuild((u) => u..isLoading = false)));
      dispatchViewEvent(NavigateScreen(AppRoutes.adminScreen));
    } else {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u
          ..isLoading = false
          ..passwordError =
              AppLocalization.currentLocalization().adminPasswordIncorrect),
      ));
    }
  }
}
