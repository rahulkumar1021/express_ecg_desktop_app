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
        ..emailController = TextEditingController()
        ..passwordController = TextEditingController()
        ..isLoginButtonLoading = false
        ..isEmailError = ''
        ..isPasswordError = ''
        ..errorMessage = '')
      .build();

  TextEditingController? getTextController({
    required LoginTextFieldEnum loginTextFieldEnum,
  }) {
    switch (loginTextFieldEnum) {
      case LoginTextFieldEnum.email:
        return state.emailController;
      case LoginTextFieldEnum.password:
        return state.passwordController;
    }
  }

  void _textChangeEvent(TextChangeEvent event, __) {
    switch (event.loginTextFieldEnum) {
      case LoginTextFieldEnum.email:
        add(
          UpdateSignUpState(
            state.rebuild((u) => u..isEmailError = ''),
          ),
        );

      case LoginTextFieldEnum.password:
        add(
          UpdateSignUpState(
            state.rebuild((u) => u..isPasswordError = ''),
          ),
        );
    }
  }

  Future<void> _signUpTapEvent(_, __) async {
    if (!_isValidData()) return;

    try {
      final success = await _hiveService.addUser(
        email: state.emailController.text.trim(),
        password: state.passwordController.text.trim(),
      );

      if (success) {
        dispatchViewEvent(
          DisplayMessage(
            message: AppLocalization.currentLocalization().signUpSuccessToast,
            type: DisplayMessageType.toast,
          ),
        );

        await Future.delayed(const Duration(milliseconds: 500));
        dispatchViewEvent(NavigateScreen(AppRoutes.loginScreen));
      } else {
        dispatchViewEvent(
          DisplayMessage(
            message:
                AppLocalization.currentLocalization().userAlreadyExistsToast,
            type: DisplayMessageType.toast,
          ),
        );
      }
    } catch (e) {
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
    final email = state.emailController.text.trim();
    final password = state.passwordController.text.trim();
    if (email.isEmpty) {
      add(
        UpdateSignUpState(
          state.rebuild(
            (u) => u.isEmailError =
                AppLocalization.currentLocalization().userNameEmptyToast,
          ),
        ),
      );
      return false;
    }
    if (password.isEmpty) {
      add(
        UpdateSignUpState(
          state.rebuild(
            (u) => u.isPasswordError =
                AppLocalization.currentLocalization().passwordEmptyToast,
          ),
        ),
      );
      return false;
    }

    return true;
  }

  String getErrorText(LoginTextFieldEnum type) =>
      type == LoginTextFieldEnum.email
          ? state.isEmailError
          : state.isPasswordError;
}
