import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../api/model/login_model.dart';
import '../../core/utils/enum.dart';
import '../../localization/app_localization.dart';
import '../../service/login/login_service.dart';
import '../../service/storage/secure_storage_service.dart';
import 'login_contract.dart';

class LoginBloc extends BaseBloc<LoginEvent, LoginData> {
  LoginBloc(this._loginService, this._secureStorageService) : super(initState) {
    on<InitLoginEvent>(_initLoginEvent);
    on<LoginButtonTapEvent>(_loginButtonTapEvent);
    on<RememberMeCheckedEvent>(_rememberMeCheckedEvent);
    on<TextChangeEvent>(_textChangeEvent);
    on<SetRememberMeStatusEvent>(_setRememberMeStatusEvent);
    on<CheckRememberMeStatusEvent>(_checkRememberMeStatusEvent);
    on<UpdateLoginStateEvent>((event, emit) => emit(event.state));
  }

  final LoginService _loginService;
  final SecureStorageService _secureStorageService;

  static LoginData get initState => (LoginDataBuilder()
        ..state = ScreenState.content
        ..userName = ''
        ..password = ''
        ..isLoginButtonLoading = false
        ..rememberMeChecked = false
        ..errorMessage = '')
      .build();

  Future<void> _initLoginEvent(_, __) async {
    var rememberMeStatus = await _secureStorageService.getRememberMeStatus;
    add((UpdateLoginStateEvent(state.rebuild((u) => u
      ..state = ScreenState.content
      ..rememberMeChecked = rememberMeStatus == 'true'
      ..userNameTextController = TextEditingController()
      ..passwordTextController = TextEditingController()))));
    add(CheckRememberMeStatusEvent());
  }

  void _textChangeEvent(TextChangeEvent event, __) {
    switch (event.textFieldType) {
      case LoginTextFieldEnum.userName:
        add(UpdateLoginStateEvent(
            state.rebuild((u) => u..userName = event.text)));
      case LoginTextFieldEnum.password:
        add(UpdateLoginStateEvent(
            state.rebuild((u) => u..password = event.text)));
    }
  }

  void _checkRememberMeStatusEvent(_, __) async {
    state.userNameTextController?.text =
        await _secureStorageService.getUserName;
    state.passwordTextController?.text =
        await _secureStorageService.getPassword;
    add((UpdateLoginStateEvent(state.rebuild((u) => u
      ..userName = state.userNameTextController?.text
      ..password = state.passwordTextController?.text))));
  }

  void _updateLoginLoadingState(bool status) => add((UpdateLoginStateEvent(
      state.rebuild((u) => u..isLoginButtonLoading = status))));

  void _rememberMeCheckedEvent(RememberMeCheckedEvent event, emit) =>
      add((UpdateLoginStateEvent(state
          .rebuild((u) => u..rememberMeChecked = event.rememberMeChecked))));

  bool _emptyTextFiled() {
    if (!state.isValidUserName) {
      _dispatchMessage(
          message: AppLocalization.currentLocalization().userNameEmptyToast);
      return false;
    } else if (!state.isValidPassword) {
      _dispatchMessage(
          message: AppLocalization.currentLocalization().passwordEmptyToast);
      return false;
    }
    return true;
  }

  void _setRememberMeStatusEvent(_, __) async {
    await _secureStorageService.setUserSecrets(
        userName: state.rememberMeChecked ? state.userName : '',
        password: state.rememberMeChecked ? state.password : '');
    await _secureStorageService.setRememberMeStatus(
        status: '${state.rememberMeChecked}');
  }

  void _loginButtonTapEvent(_, __) async {
    if (_emptyTextFiled()) {
      _updateLoginLoadingState(true);
      await _loginService
          .loginUser(username: state.userName, password: state.password)
          .then((response) async {
        if (response.errorResult == null && response.data != null) {
          if (response.data!.jsonResponse?[0].status.toString() == 'true') {
            UserData userData = response.data!.jsonResponse!.first;
            userData
              ..uName = state.userName
              ..password = state.password;
            add(SetRememberMeStatusEvent());
            await _loginService.saveUserDetails(userData).then((_) async {
              // _eventBus.sendEvent(SyncServerDataBusEvent());
              _dispatchMessage(
                  message:
                      AppLocalization.currentLocalization().loginSuccessToast);
            });
          } else {
            _dispatchMessage(
                message:
                    AppLocalization.currentLocalization().loginFailedToast);
          }
        } else {
          _dispatchMessage(message: response.errorResult!.errorMessage);
        }
        _updateLoginLoadingState(false);
      }).catchError((error) {
        _dispatchMessage(message: error.toString());
        _updateLoginLoadingState(false);
      });
    }
  }

  TextEditingController? getTextEditingController(
          LoginTextFieldEnum loginTextFieldType) =>
      loginTextFieldType == LoginTextFieldEnum.userName
          ? state.userNameTextController
          : state.passwordTextController;

  void _dispatchMessage({required String message}) => dispatchViewEvent(
      DisplayMessage(type: DisplayMessageType.toast, message: message));
}
