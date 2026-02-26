import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/constants.dart';
import '../../core/utils/routes.dart';
import '../../core/utils/transition_duration.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/hive_service.dart';
import '../../service/main_app/user_service.dart';
import 'admin_auth_data.dart';

class AdminAuthBloc extends BaseBloc<AdminAuthEvent, AdminAuthData> {
  AdminAuthBloc(this._hiveService, this._userService) : super(_initState) {
    on<AdminAuthPasswordChangedEvent>(_onPasswordChanged);
    on<AdminAuthSubmitEvent>(_onSubmit);
    on<AdminAuthSupportKeyChangedEvent>(_onSupportKeyChanged);
    on<AdminAuthVerifySupportKeyEvent>(_onVerifySupportKey);
    on<AdminAuthResetPasswordEvent>(_onResetPassword);
    on<AdminAuthResetForgotPasswordStateEvent>(_onResetForgotPasswordState);
    on<UpdateAdminAuthState>((e, emit) => emit(e.state));
  }

  final HiveService _hiveService;
  final UserService _userService;

  static AdminAuthData get _initState => (AdminAuthDataBuilder()
    ..state = ScreenState.content
    ..passwordController = TextEditingController()
    ..passwordError = ''
    ..isLoading = false
    ..isSupportKeyVerified = false
    ..supportKeyError = ''
    ..isResettingPassword = false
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
    final loc = AppLocalization.currentLocalization();
    final password = state.passwordController.text;

    if (password.isEmpty) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u..passwordError = loc.passwordEmptyToast),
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
          ..passwordError = loc.adminPasswordIncorrect),
      ));
    }
  }

  void _onSupportKeyChanged(AdminAuthSupportKeyChangedEvent _, __) {
    if (state.supportKeyError.isNotEmpty) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u..supportKeyError = ''),
      ));
    }
  }

  Future<void> _onVerifySupportKey(
      AdminAuthVerifySupportKeyEvent event, _) async {
    final loc = AppLocalization.currentLocalization();

    if (event.key.isEmpty) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u..supportKeyError = loc.enterSecretKey),
      ));
      return;
    }

    add(UpdateAdminAuthState( 
      state.rebuild((u) => u
        ..supportKeyError = ''
        ..isSupportKeyVerified = false
        ..isLoading = true),
    ));
    await Future.delayed(TransitionDuration.slow);

    final isValid = event.key == AppConstants.kSupportSecretKey;

    if (isValid) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u
          ..isLoading = false
          ..isSupportKeyVerified = true
          ..supportKeyError = ''),
      ));
    } else {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u
          ..isLoading = false
          ..isSupportKeyVerified = false
          ..supportKeyError = loc.invalidSupportKey),
      ));
    }
  }

  Future<void> _onResetPassword(AdminAuthResetPasswordEvent event, _) async {
    final loc = AppLocalization.currentLocalization();

    if (event.newPassword.trim().isEmpty) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u..supportKeyError = loc.enterNewPasswordError),
      ));
      return;
    }
    if (event.newPassword.trim().length < 6) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u..supportKeyError = loc.passwordMinSixChars),
      ));
      return;
    }
    if (event.newPassword.trim() != event.confirmPassword.trim()) {
      add(UpdateAdminAuthState(
        state.rebuild((u) => u..supportKeyError = loc.passwordNotMatch),
      ));
      return;
    }

    add(UpdateAdminAuthState(
      state.rebuild((u) => u..isResettingPassword = true),
    ));

    final success = await _hiveService.resetAdminPassword(
      newPassword: event.newPassword.trim(),
    );

    add(UpdateAdminAuthState(
      state.rebuild((u) => u
        ..isResettingPassword = false
        ..isSupportKeyVerified = false
        ..supportKeyError = ''),
    ));

    dispatchViewEvent(
      DisplayMessage(
        message: success
            ? loc.passwordResetSuccess
            : loc.somethingWentWrongToast,
        type: DisplayMessageType.toast,
      ),
    );
  }

  void _onResetForgotPasswordState(_, __) {
    add(UpdateAdminAuthState(
      state.rebuild((u) => u
        ..isSupportKeyVerified = false
        ..supportKeyError = ''
        ..isLoading = false
        ..isResettingPassword = false),
    ));
  }
}