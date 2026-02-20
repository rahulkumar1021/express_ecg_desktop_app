import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/enum.dart';
import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/hive_service.dart';
import 'signup_data.dart';

class SignUpBloc extends BaseBloc<SignUpEvent, SignUpData> {
  SignUpBloc(this._hiveService) : super(initState) {
    on<SignUpTapEvent>(_signUpTapEvent);
    on<TextChangeEvent>(_textChangeEvent);
    on<UpdateSignUpState>((event, emit) => emit(event.state));
  }

  final HiveService _hiveService;

  static SignUpData get initState => (SignUpDataBuilder()
        ..state = ScreenState.content
        ..userNameController = TextEditingController()
        ..passwordController = TextEditingController()
        ..isLoginButtonLoading = false
        ..isUserNameError = ''
        ..isPasswordError = ''
        ..errorMessage = '')
      .build();

  TextEditingController? getTextController({
    required LoginTextFieldEnum loginTextFieldEnum,
  }) {
    switch (loginTextFieldEnum) {
      case LoginTextFieldEnum.userName:
        return state.userNameController;
      case LoginTextFieldEnum.password:
        return state.passwordController;
    }
  }

  void _textChangeEvent(TextChangeEvent event, __) {
    switch (event.loginTextFieldEnum) {
      case LoginTextFieldEnum.userName:
        add(UpdateSignUpState(
          state.rebuild((u) => u..isUserNameError = ''),
        ));
      case LoginTextFieldEnum.password:
        add(UpdateSignUpState(
          state.rebuild((u) => u..isPasswordError = ''),
        ));
    }
  }

  Future<void> _signUpTapEvent(_, __) async {
    if (!_isValidData()) return;

    add(UpdateSignUpState(
        state.rebuild((u) => u..isLoginButtonLoading = true)));

    try {
      final result = await _hiveService.addUser(
        email: state.userNameController.text.trim(),
        password: state.passwordController.text.trim(),
      );

      add(UpdateSignUpState(
          state.rebuild((u) => u..isLoginButtonLoading = false)));

      switch (result) {
        case AddUserResult.success:
          dispatchViewEvent(
            DisplayMessage(
              message: AppLocalization.currentLocalization().signUpSuccessToast,
              type: DisplayMessageType.toast,
            ),
          );
          dispatchViewEvent(NavigateScreen(AppRoutes.loginScreen));

        case AddUserResult.alreadyExists:
          dispatchViewEvent(
            DisplayMessage(
              message:
                  AppLocalization.currentLocalization().userAlreadyExistsToast,
              type: DisplayMessageType.toast,
            ),
          );

        case AddUserResult.limitReached:
          dispatchViewEvent(
            DisplayMessage(
              message:
                  AppLocalization.currentLocalization().userLimitReachedToast,
              type: DisplayMessageType.toast,
            ),
          );
      }
    } catch (e) {
      add(UpdateSignUpState(
          state.rebuild((u) => u..isLoginButtonLoading = false)));
      dispatchViewEvent(
        DisplayMessage(
          message:
              AppLocalization.currentLocalization().somethingWentWrongToast,
          type: DisplayMessageType.toast,
        ),
      );
    }
  }

  bool _isValidData() {
    final email = state.userNameController.text.trim();
    final password = state.passwordController.text.trim();

    if (email.isEmpty) {
      add(UpdateSignUpState(
        state.rebuild(
          (u) => u.isUserNameError =
              AppLocalization.currentLocalization().userNameEmptyToast,
        ),
      ));
      return false;
    }
    if (password.isEmpty) {
      add(UpdateSignUpState(
        state.rebuild(
          (u) => u.isPasswordError =
              AppLocalization.currentLocalization().passwordEmptyToast,
        ),
      ));
      return false;
    }
    return true;
  }

  String getErrorText(LoginTextFieldEnum type) =>
      type == LoginTextFieldEnum.userName
          ? state.isUserNameError
          : state.isPasswordError;
}
