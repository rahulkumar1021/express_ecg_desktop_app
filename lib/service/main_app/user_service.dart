import 'dart:async';

import '../../../../core/cache/preference_store.dart';
import '../../api/model/login_model.dart';

class UserService {
  UserService(this._preferenceStore);

  final PreferenceStore _preferenceStore;

  UserModel? _currentUserData;

  Future<void> init() async {}

  Future<bool> signOut() async {
    await _preferenceStore.setIsLoggedIn(false);
    await _preferenceStore.setIsAdmin(false);
    _currentUserData = null;
    return true;
  }

  Future<bool> setIsLoggedIn(bool isLoggedIn) async =>
      _preferenceStore.setIsLoggedIn(isLoggedIn);

  bool get isLoggedIn => _preferenceStore.isLoggedIn;

  Future<bool> setIsAdmin(bool isAdmin) async =>
      _preferenceStore.setIsAdmin(isAdmin);

  bool get isAdmin => _preferenceStore.isAdmin;

  String get storedEmail => _preferenceStore.userEmail;

  String get storedPassword => _preferenceStore.userPassword;

  Future<void> saveCredentials(String email, String password) async {
    await _preferenceStore.setUserEmail(email);
    await _preferenceStore.setUserPassword(password);
  }

  Future<bool> clearAllData() async {
    await _preferenceStore.reset();
    _currentUserData = null;
    return true;
  }
}
