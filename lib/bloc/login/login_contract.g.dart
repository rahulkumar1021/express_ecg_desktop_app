// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_contract.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LoginData extends LoginData {
  @override
  final ScreenState state;
  @override
  final String? errorMessage;
  @override
  final String userName;
  @override
  final String password;
  @override
  final bool isLoginButtonLoading;
  @override
  final bool rememberMeChecked;
  @override
  final material.TextEditingController? userNameTextController;
  @override
  final material.TextEditingController? passwordTextController;

  factory _$LoginData([void Function(LoginDataBuilder)? updates]) =>
      (new LoginDataBuilder()..update(updates))._build();

  _$LoginData._(
      {required this.state,
      this.errorMessage,
      required this.userName,
      required this.password,
      required this.isLoginButtonLoading,
      required this.rememberMeChecked,
      this.userNameTextController,
      this.passwordTextController})
      : super._() {
    BuiltValueNullFieldError.checkNotNull(state, r'LoginData', 'state');
    BuiltValueNullFieldError.checkNotNull(userName, r'LoginData', 'userName');
    BuiltValueNullFieldError.checkNotNull(password, r'LoginData', 'password');
    BuiltValueNullFieldError.checkNotNull(
        isLoginButtonLoading, r'LoginData', 'isLoginButtonLoading');
    BuiltValueNullFieldError.checkNotNull(
        rememberMeChecked, r'LoginData', 'rememberMeChecked');
  }

  @override
  LoginData rebuild(void Function(LoginDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LoginDataBuilder toBuilder() => new LoginDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LoginData &&
        state == other.state &&
        errorMessage == other.errorMessage &&
        userName == other.userName &&
        password == other.password &&
        isLoginButtonLoading == other.isLoginButtonLoading &&
        rememberMeChecked == other.rememberMeChecked &&
        userNameTextController == other.userNameTextController &&
        passwordTextController == other.passwordTextController;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, errorMessage.hashCode);
    _$hash = $jc(_$hash, userName.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jc(_$hash, isLoginButtonLoading.hashCode);
    _$hash = $jc(_$hash, rememberMeChecked.hashCode);
    _$hash = $jc(_$hash, userNameTextController.hashCode);
    _$hash = $jc(_$hash, passwordTextController.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LoginData')
          ..add('state', state)
          ..add('errorMessage', errorMessage)
          ..add('userName', userName)
          ..add('password', password)
          ..add('isLoginButtonLoading', isLoginButtonLoading)
          ..add('rememberMeChecked', rememberMeChecked)
          ..add('userNameTextController', userNameTextController)
          ..add('passwordTextController', passwordTextController))
        .toString();
  }
}

class LoginDataBuilder implements Builder<LoginData, LoginDataBuilder> {
  _$LoginData? _$v;

  ScreenState? _state;
  ScreenState? get state => _$this._state;
  set state(ScreenState? state) => _$this._state = state;

  String? _errorMessage;
  String? get errorMessage => _$this._errorMessage;
  set errorMessage(String? errorMessage) => _$this._errorMessage = errorMessage;

  String? _userName;
  String? get userName => _$this._userName;
  set userName(String? userName) => _$this._userName = userName;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  bool? _isLoginButtonLoading;
  bool? get isLoginButtonLoading => _$this._isLoginButtonLoading;
  set isLoginButtonLoading(bool? isLoginButtonLoading) =>
      _$this._isLoginButtonLoading = isLoginButtonLoading;

  bool? _rememberMeChecked;
  bool? get rememberMeChecked => _$this._rememberMeChecked;
  set rememberMeChecked(bool? rememberMeChecked) =>
      _$this._rememberMeChecked = rememberMeChecked;

  material.TextEditingController? _userNameTextController;
  material.TextEditingController? get userNameTextController =>
      _$this._userNameTextController;
  set userNameTextController(
          material.TextEditingController? userNameTextController) =>
      _$this._userNameTextController = userNameTextController;

  material.TextEditingController? _passwordTextController;
  material.TextEditingController? get passwordTextController =>
      _$this._passwordTextController;
  set passwordTextController(
          material.TextEditingController? passwordTextController) =>
      _$this._passwordTextController = passwordTextController;

  LoginDataBuilder();

  LoginDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _state = $v.state;
      _errorMessage = $v.errorMessage;
      _userName = $v.userName;
      _password = $v.password;
      _isLoginButtonLoading = $v.isLoginButtonLoading;
      _rememberMeChecked = $v.rememberMeChecked;
      _userNameTextController = $v.userNameTextController;
      _passwordTextController = $v.passwordTextController;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LoginData other) {
    ArgumentError.checkNotNull(other, 'other');
    _$v = other as _$LoginData;
  }

  @override
  void update(void Function(LoginDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LoginData build() => _build();

  _$LoginData _build() {
    final _$result = _$v ??
        new _$LoginData._(
            state: BuiltValueNullFieldError.checkNotNull(
                state, r'LoginData', 'state'),
            errorMessage: errorMessage,
            userName: BuiltValueNullFieldError.checkNotNull(
                userName, r'LoginData', 'userName'),
            password: BuiltValueNullFieldError.checkNotNull(
                password, r'LoginData', 'password'),
            isLoginButtonLoading: BuiltValueNullFieldError.checkNotNull(
                isLoginButtonLoading, r'LoginData', 'isLoginButtonLoading'),
            rememberMeChecked: BuiltValueNullFieldError.checkNotNull(
                rememberMeChecked, r'LoginData', 'rememberMeChecked'),
            userNameTextController: userNameTextController,
            passwordTextController: passwordTextController);
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
