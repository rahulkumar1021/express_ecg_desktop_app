import 'package:flutter/cupertino.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/enum.dart';
import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/hive_service.dart';
import '../../service/main_app/user_service.dart';
import 'login_data.dart';

class LoginBloc extends BaseBloc<LoginEvent, LoginData> {
  LoginBloc(
      this._userService,
      this._hiveService,
      ) : super(initState) {
    on<InitLoginEvent>(_initLoginEvent);
    on<LoginButtonTapEvent>(_loginButtonTapEvent);
    on<SignUpButtonTapEvent>(_signUpButtonTapEvent);
    on<TextChangeEvent>(_textChangeEvent);
    on<UpdateLoginState>((event, emit) => emit(event.state));
  }

  static LoginData get initState => (LoginDataBuilder()
    ..state = ScreenState.content
    ..emailController = TextEditingController()
    ..passwordController = TextEditingController()
    ..isButtonLoading = false
    ..useNameError = ''
    ..passwordError = ''
    ..errorMessage = '')
      .build();
  final UserService _userService;
  final HiveService _hiveService;

  void _initLoginEvent(_, __) {
    // Pre-fill email from stored credentials
    final storedEmail = _userService.storedEmail;
    if (storedEmail.isNotEmpty) {
      state.emailController.text = storedEmail;
    }
  }

  void _textChangeEvent(TextChangeEvent event, __) {
    switch (event.loginTextFieldEnum) {
      case LoginTextFieldEnum.email:
        return add(
          UpdateLoginState(
            state.rebuild(
                  (u) => u..useNameError = '',
            ),
          ),
        );
      case LoginTextFieldEnum.password:
        return add(
          UpdateLoginState(
            state.rebuild(
                  (u) => u..passwordError = '',
            ),
          ),
        );
    }
  }

  Future<void> _loginButtonTapEvent(_, __) async {
    if (_isValidData()) {
      try {
        final email = state.emailController.text.trim();
        final password = state.passwordController.text;

        final isValid = await _hiveService.validateUser(
          email: email,
          password: password,
        );

        if (isValid) {
          // Save credentials for next time
          await _userService.saveCredentials(email, password);
          await _userService.setIsLoggedIn(true);

          dispatchViewEvent(
            DisplayMessage(
              message: AppLocalization.currentLocalization().loginSuccessToast,
              type: DisplayMessageType.toast,
            ),
          );
          await Future.delayed(const Duration(milliseconds: 500));
          dispatchViewEvent(NavigateScreen(AppRoutes.homeScreen));
        } else {
          dispatchViewEvent(
            DisplayMessage(
              message:
              AppLocalization.currentLocalization().invalidCredentialsToast,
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
  }

  void _signUpButtonTapEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.signUpScreen));

  TextEditingController? getController({
    required LoginTextFieldEnum loginTextFieldEnum,
  }) {
    switch (loginTextFieldEnum) {
      case LoginTextFieldEnum.email:
        return state.emailController;
      case LoginTextFieldEnum.password:
        return state.passwordController;
    }
  }

  bool _isValidData() {
    if (_validateData(state.emailController.text)) {
      add(
        UpdateLoginState(
          state.rebuild(
                (u) => u.useNameError = _validateData(state.emailController.text)
                ? AppLocalization.currentLocalization().userNameEmptyToast
                : '',
          ),
        ),
      );
      return false;
    } else if (_validateData(state.passwordController.text)) {
      add(
        UpdateLoginState(
          state.rebuild(
                (u) => u.passwordError =
            _validateData(state.passwordController.text)
                ? AppLocalization.currentLocalization().passwordEmptyToast
                : '',
          ),
        ),
      );
      return false;
    } else {
      return true;
    }
  }

  String getErrorText(LoginTextFieldEnum loginTextFieldType) =>
      loginTextFieldType == LoginTextFieldEnum.email
          ? state.useNameError
          : state.passwordError;

  bool _validateData(String text) => text.isEmpty ? true : false;
}