import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_enums_extensions.dart';
import '../utils/enum.dart';

class PreferenceStore {
  late SharedPreferences _sharedPreferences;
  static const String _IS_LOGGED_IN = 'is_logged_in';
  static const String _USER_EMAIL = 'user_email';
  static const String _USER_PASSWORD = 'user_password';

  PreferenceStore();

  Future<void> init() async => _sharedPreferences = await SharedPreferences.getInstance();

  Future<bool> reset() async {
    await _sharedPreferences.clear();
    _sharedPreferences = await SharedPreferences.getInstance();
    return true;
  }

  Future<void> resetValue() async {
    for (int index = 0; index < SharedPreferenceStore.values.length; index++) {
      await _sharedPreferences.remove(SharedPreferenceStore.values[index].preferenceKey);
    }
  }

  Future<bool> setValue(
      {required SharedPreferenceStore value, required dynamic data}) async {
    switch (value.getRuntimeType) {
      case const (bool):
        return await _sharedPreferences.setBool(
            value.preferenceKey, data as bool);
      case const (String):
        return await _sharedPreferences.setString(
            value.preferenceKey, data as String);
    }
    return false;
  }

  dynamic getValue({required SharedPreferenceStore value}) {
    switch (value.getRuntimeType) {
      case const (bool):
        return _sharedPreferences.getBool(value.preferenceKey) ?? false;
      case const (String):
        return _sharedPreferences.getString(value.preferenceKey) ?? '';
    }
  }

  Future<bool> setIsLoggedIn(bool isLoggedIn) async {
    final result = await _sharedPreferences.setBool(_IS_LOGGED_IN, isLoggedIn);
    await _sharedPreferences.reload();
    return result;
  }

  bool get isLoggedIn {
    return _sharedPreferences.getBool(_IS_LOGGED_IN) ?? false;
  }

  // Store user credentials
  Future<bool> setUserEmail(String email) async {
    final result = await _sharedPreferences.setString(_USER_EMAIL, email);
    await _sharedPreferences.reload();
    return result;
  }

  String get userEmail {
    return _sharedPreferences.getString(_USER_EMAIL) ?? '';
  }

  Future<bool> setUserPassword(String password) async {
    final result = await _sharedPreferences.setString(_USER_PASSWORD, password);
    await _sharedPreferences.reload();
    return result;
  }

  String get userPassword {
    return _sharedPreferences.getString(_USER_PASSWORD) ?? '';
  }
}