import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants.dart';

class SecureStorageService {
  late final FlutterSecureStorage storage;

  Future<void> init() async {
    if (Platform.isAndroid) {
      storage = FlutterSecureStorage(aOptions: _getAndroidOptions);
    } else {
      storage = const FlutterSecureStorage();
    }
  }

  AndroidOptions get _getAndroidOptions => const AndroidOptions(
        encryptedSharedPreferences: true,
      );

  Future<void> setUserSecrets(
      {required String userName, required String password}) async {
    await storage.write(key: AppConstants.kSecureUsername, value: userName);
    await storage.write(key: AppConstants.kSecurePassword, value: password);
  }

  Future<void> setRememberMeStatus({required String status}) async =>
      await storage.write(key: AppConstants.kSecureRememberMe, value: status);

  Future<String> get getUserName async =>
      await storage.read(key: AppConstants.kSecureUsername) ?? '';

  Future<String> get getPassword async =>
      await storage.read(key: AppConstants.kSecurePassword) ?? '';

  Future<String> get getRememberMeStatus async =>
      await storage.read(key: AppConstants.kSecureRememberMe) ?? '';
}
