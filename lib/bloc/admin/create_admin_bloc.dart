import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/hive_service.dart';
import 'create_admin_data.dart';

class CreateAdminBloc extends BaseBloc<CreateAdminEvent, CreateAdminData> {
  CreateAdminBloc(this._hiveService) : super(_initState) {
    on<CreateAdminSubmitEvent>(_onSubmit);
    on<CreateAdminFieldChangedEvent>(_onFieldChanged);
    on<UpdateCreateAdminState>((e, emit) => emit(e.state));
  }

  final HiveService _hiveService;

  static CreateAdminData get _initState => (CreateAdminDataBuilder()
        ..state = ScreenState.content
        ..usernameController = TextEditingController()
        ..passwordController = TextEditingController()
        ..confirmPasswordController = TextEditingController()
        ..usernameError = ''
        ..passwordError = ''
        ..confirmPasswordError = ''
        ..isLoading = false
        ..errorMessage = '')
      .build();

  void _onFieldChanged(CreateAdminFieldChangedEvent event, _) =>
      add(UpdateCreateAdminState(state.rebuild((u) {
        switch (event.field) {
          case CreateAdminField.username:
            u.usernameError = '';
          case CreateAdminField.password:
            u.passwordError = '';
          case CreateAdminField.confirmPassword:
            u.confirmPasswordError = '';
        }
      })));

  Future<void> _onSubmit(_, __) async {
    if (!_validate()) return;

    add(UpdateCreateAdminState(state.rebuild((u) => u..isLoading = true)));

    final success = await _hiveService.createAdmin(
      username: state.usernameController.text.trim(),
      password: state.passwordController.text,
    );

    add(UpdateCreateAdminState(state.rebuild((u) => u..isLoading = false)));

    if (success) {
      dispatchViewEvent(
        DisplayMessage(
          message:
              AppLocalization.currentLocalization().adminAccountCreateSuccess,
          type: DisplayMessageType.toast,
        ),
      );
      dispatchViewEvent(NavigateScreen(AppRoutes.loginScreen));
    } else {
      dispatchViewEvent(
        DisplayMessage(
          message: AppLocalization.currentLocalization().adminAlreadyExist,
          type: DisplayMessageType.toast,
        ),
      );
    }
  }

  bool _validate() {
    final username = state.usernameController.text.trim();
    final password = state.passwordController.text;
    final confirm = state.confirmPasswordController.text;

    if (username.isEmpty) {
      add(UpdateCreateAdminState(
        state.rebuild((u) => u..usernameError = 'Username cannot be empty'),
      ));
      return false;
    }
    if (username.length < 3) {
      add(UpdateCreateAdminState(
        state.rebuild(
            (u) => u..usernameError = 'Username must be at least 3 characters'),
      ));
      return false;
    }
    if (password.isEmpty) {
      add(UpdateCreateAdminState(
        state.rebuild((u) => u..passwordError = 'Password cannot be empty'),
      ));
      return false;
    }
    if (password.length < 6) {
      add(UpdateCreateAdminState(
        state.rebuild(
            (u) => u..passwordError = 'Password must be at least 6 characters'),
      ));
      return false;
    }
    if (confirm.isEmpty) {
      add(UpdateCreateAdminState(
        state.rebuild(
            (u) => u..confirmPasswordError = 'Please confirm your password'),
      ));
      return false;
    }
    if (password != confirm) {
      add(UpdateCreateAdminState(
        state
            .rebuild((u) => u..confirmPasswordError = 'Passwords do not match'),
      ));
      return false;
    }
    return true;
  }
}
