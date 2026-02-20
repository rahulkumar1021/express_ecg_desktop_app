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
    on<TextChangeEvent>(_textChangeEvent);
    on<UpdateLoginState>((event, emit) => emit(event.state));
  }

  static LoginData get initState => (LoginDataBuilder()
        ..state = ScreenState.content
        ..userNameController = TextEditingController()
        ..passwordController = TextEditingController()
        ..isButtonLoading = false
        ..useNameError = ''
        ..passwordError = ''
        ..isAdmin = false
        ..errorMessage = '')
      .build();

  final UserService _userService;
  final HiveService _hiveService;

  void _initLoginEvent(_, __) {
    final storedEmail = _userService.storedEmail;
    if (storedEmail.isNotEmpty) {
      state.userNameController.text = storedEmail;
    }
  }

  void _textChangeEvent(TextChangeEvent event, __) {
    switch (event.loginTextFieldEnum) {
      case LoginTextFieldEnum.userName:
        return add(
          UpdateLoginState(
            state.rebuild((u) => u..useNameError = ''),
          ),
        );
      case LoginTextFieldEnum.password:
        return add(
          UpdateLoginState(
            state.rebuild((u) => u..passwordError = ''),
          ),
        );
    }
  }

  Future<void> _loginButtonTapEvent(_, __) async {
    if (!_isValidData()) return;

    add(UpdateLoginState(state.rebuild((u) => u..isButtonLoading = true)));

    try {
      final email = state.userNameController.text.trim();
      final password = state.passwordController.text;

      final isValid = await _hiveService.validateUser(
        email: email,
        password: password,
      );

      add(UpdateLoginState(state.rebuild((u) => u..isButtonLoading = false)));

      if (isValid) {
        await _userService.saveCredentials(email, password);
        await _userService.setIsLoggedIn(true);
        await _userService.setIsAdmin(false);
        _hiveService.setLoggedInUser(email);

        dispatchViewEvent(
          DisplayMessage(
            message: AppLocalization.currentLocalization().loginSuccessToast,
            type: DisplayMessageType.toast,
          ),
        );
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
      add(UpdateLoginState(state.rebuild((u) => u..isButtonLoading = false)));
      dispatchViewEvent(
        DisplayMessage(
          message:
              AppLocalization.currentLocalization().somethingWentWrongToast,
          type: DisplayMessageType.toast,
        ),
      );
    }
  }

  TextEditingController? getController({
    required LoginTextFieldEnum loginTextFieldEnum,
  }) {
    switch (loginTextFieldEnum) {
      case LoginTextFieldEnum.userName:
        return state.userNameController;
      case LoginTextFieldEnum.password:
        return state.passwordController;
    }
  }

  bool _isValidData() {
    if (_validateData(state.userNameController.text)) {
      add(
        UpdateLoginState(
          state.rebuild(
            (u) => u.useNameError =
                AppLocalization.currentLocalization().userNameEmptyToast,
          ),
        ),
      );
      return false;
    }
    if (_validateData(state.passwordController.text)) {
      add(
        UpdateLoginState(
          state.rebuild(
            (u) => u.passwordError =
                AppLocalization.currentLocalization().passwordEmptyToast,
          ),
        ),
      );
      return false;
    }
    return true;
  }

  String getErrorText(LoginTextFieldEnum loginTextFieldType) =>
      loginTextFieldType == LoginTextFieldEnum.userName
          ? state.useNameError
          : state.passwordError;

  bool _validateData(String text) => text.trim().isEmpty;
}
