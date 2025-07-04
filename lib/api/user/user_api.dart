import 'package:flutter_base_architecture_plugin/imports/api_imports.dart';

import '../api_names.dart';
import '../model/login_model.dart';

class UserApi {
  UserApi(this._apiClient);

  final RestApiClient _apiClient;

  Future<ResponseEntity<LoginModel>> loginUser(
      {required String username, required String password}) async {
    final response = await _apiClient.request(
      path: Apis.login,
      requestMethod: RequestMethod.get,
      data: RequestData(
          data: {'appUsername': username, 'appPassword': password},
          type: RequestDataType.query),
    );
    if (response.isSuccess) {
      return ResponseEntity(LoginModel.fromJson(response.data), null);
    }
    return ResponseEntity(null, response.errorResult);
  }
}
