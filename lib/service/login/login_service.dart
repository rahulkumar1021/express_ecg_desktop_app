import 'package:flutter_base_architecture_plugin/imports/api_imports.dart';

import '../../../api/model/login_model.dart';
import '../../api/user/user_api.dart';
import '../main_app/user_service.dart';

class LoginService {
  LoginService(this._userApi, this._userService);

  final UserService _userService;
  final UserApi _userApi;

  Future<void> saveUserDetails(UserData userData) async =>
      await _userService.saveUserDetails(userData);

  Future<ResponseEntity<LoginModel>> loginUser(
          {required String username, required String password}) async =>
      _userApi.loginUser(username: username, password: password);
}
