import 'dart:async';

import '../../../../core/cache/preference_store.dart';
import '../../api/model/login_model.dart';

class UserService {
  UserService(this._preferenceStore);

  final PreferenceStore _preferenceStore;

  UserModel? _currentUserData;

  Future<void> init() async {}

  Future<bool> signOut() async {
    // Only clear isLoggedIn flag, keep credentials stored
    await _preferenceStore.setIsLoggedIn(false);
    _currentUserData = null;
    return true;
  }

  Future<bool> setIsLoggedIn(bool isLoggedIn) async =>
      _preferenceStore.setIsLoggedIn(isLoggedIn);

  bool get isLoggedIn => _preferenceStore.isLoggedIn;

  // Get stored email
  String get storedEmail => _preferenceStore.userEmail;

  // Get stored password
  String get storedPassword => _preferenceStore.userPassword;

  // Save credentials
  Future<void> saveCredentials(String email, String password) async {
    await _preferenceStore.setUserEmail(email);
    await _preferenceStore.setUserPassword(password);
  }

  // Clear all data including credentials
  Future<bool> clearAllData() async {
    await _preferenceStore.reset();
    _currentUserData = null;
    return true;
  }
}