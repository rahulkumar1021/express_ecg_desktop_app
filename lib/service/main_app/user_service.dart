import 'dart:async';
import 'dart:convert';

import '../../../../core/cache/preference_store.dart';
import '../../api/model/login_model.dart';
import '../../core/utils/enum.dart';

class UserService {
  UserService(this._preferenceStore);

  final PreferenceStore _preferenceStore;

  UserData? _currentUserData;
  Future<void> init() async {
    _currentUserData =
        _preferenceStore.getValue(SharedPreferenceStore.USER_INFO);
  }

  Future<bool> signOut() async {
    if (_currentUserData == null) {
      return false;
    }
    _currentUserData = null;
    return true;
  }

  Future<bool> setUserLoggedIn() async => await _preferenceStore.setValue(
      SharedPreferenceStore.IS_USER_LOGIN_STATUS, true);

  Future<void> saveUserDetails(UserData loginRes) async =>
      await _preferenceStore.setValue(
          SharedPreferenceStore.USER_INFO, jsonEncode(loginRes.toJson()));

  bool get isLoggedIn =>
      _preferenceStore.getValue(SharedPreferenceStore.IS_USER_LOGIN_STATUS) ??
      false;

  UserData get userInfo {
    var jsonString = _preferenceStore.getValue(SharedPreferenceStore.USER_INFO);
    final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
    return UserData.fromJson(jsonMap);
  }
}
