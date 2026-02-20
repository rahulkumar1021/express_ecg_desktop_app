import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants.dart';
import 'model/admin_data_hive.dart';
import 'model/patient_data_hive.dart';
import 'model/user_data_hive.dart';

const int kMaxUserLimit = 5;

class HiveService {
  // ─── Session tracking ───────────────────────────────────────────────────────
  String? _currentLoggedInEmail;

  /// Returns the email of the currently logged-in user, or null if none.
  String? get currentLoggedInEmail => _currentLoggedInEmail;

  /// Call this right after a successful login to store the active session.
  void setLoggedInUser(String email) {
    _currentLoggedInEmail = email.trim().toLowerCase();
  }

  /// Call this on logout to clear the active session.
  void clearLoggedInUser() {
    _currentLoggedInEmail = null;
  }

  // ─── Init ────────────────────────────────────────────────────────────────────
  Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    await _openBoxes();
  }

  void _registerAdapters() {
    Hive.registerAdapter(PatientDataHiveAdapter());
    Hive.registerAdapter(UserDataHiveAdapter());
    Hive.registerAdapter(AdminDataHiveAdapter());
  }

  Future<void> _openBoxes() async {
    await Hive.openBox<PatientDataHive>(AppConstants.kPatientDataStatusBox);
    await Hive.openBox<UserDataHive>(AppConstants.kUserDataBox);
    await Hive.openBox<AdminDataHive>(AppConstants.kAdminDataBox);
  }

  // ─── Admin ───────────────────────────────────────────────────────────────────
  Box<AdminDataHive> get _adminBox =>
      Hive.box<AdminDataHive>(AppConstants.kAdminDataBox);

  bool get isAdminCreated => _adminBox.isNotEmpty;

  Future<bool> createAdmin({
    required String username,
    required String password,
  }) async {
    if (isAdminCreated) return false;
    await _adminBox.add(AdminDataHive(
      username: username.trim(),
      passwordHash: password,
      createdAt: DateTime.now(),
    ));
    return true;
  }

  String get adminUsername => _adminBox.values.firstOrNull?.username ?? '';

  bool validateAdminPassword(String password) {
    final admin = _adminBox.values.firstOrNull;
    if (admin == null) return false;
    return admin.passwordHash == password;
  }

  Future<bool> changeAdminPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final admin = _adminBox.values.firstOrNull;
    if (admin == null) return false;

    // Verify current password first
    if (admin.passwordHash != currentPassword) return false;

    // Update with new password
    admin.passwordHash = newPassword;
    await admin.save();
    return true;
  }

  // ─── Patient ─────────────────────────────────────────────────────────────────
  Box<PatientDataHive> get _patientDataStatusBox =>
      Hive.box<PatientDataHive>(AppConstants.kPatientDataStatusBox);

  Future<List<PatientDataHive>?> getPatientData() async =>
      _patientDataStatusBox.values.cast<PatientDataHive>().toList();

  String? getLastUsedDeviceId() {
    if (_patientDataStatusBox.isEmpty) return null;
    final all = _patientDataStatusBox.values.toList();
    for (final patient in all.reversed) {
      if (patient.deviceId != null && patient.deviceId!.isNotEmpty) {
        return patient.deviceId;
      }
    }
    return null;
  }

  Future<bool> addPatientDataHive(
      {required PatientDataHive? patientDataHive}) async {
    _patientDataStatusBox.add(PatientDataHive(
      salutationId: patientDataHive?.salutationId,
      salutationName: patientDataHive?.salutationName,
      fName: patientDataHive?.fName,
      mName: patientDataHive?.mName,
      lName: patientDataHive?.lName,
      age: patientDataHive?.age,
      dob: patientDataHive?.dob,
      genderId: patientDataHive?.genderId,
      genderName: patientDataHive?.genderName,
      address: patientDataHive?.address,
      mobileNumber: patientDataHive?.mobileNumber,
      spo2: patientDataHive?.spo2,
      systolic: patientDataHive?.systolic,
      diastolic: patientDataHive?.diastolic,
      hr: patientDataHive?.hr,
      pr: patientDataHive?.pr,
      st: patientDataHive?.st,
      rr: patientDataHive?.rr,
      qt: patientDataHive?.qt,
      qtc: patientDataHive?.qtc,
      qrs: patientDataHive?.qrs,
      pxis: patientDataHive?.pxis,
      qxis: patientDataHive?.qxis,
      txis: patientDataHive?.txis,
      reportedPatient: patientDataHive?.reportedPatient,
      deviceId: patientDataHive?.deviceId,
    ));
    return true;
  }

  Future<bool> removePatientData(
      {required PatientDataHive patientDataHive}) async {
    await _patientDataStatusBox.delete(patientDataHive.key);
    return true;
  }

  // ─── User ────────────────────────────────────────────────────────────────────
  Box<UserDataHive> get _userDataBox =>
      Hive.box<UserDataHive>(AppConstants.kUserDataBox);

  int get userCount => _userDataBox.length;

  Future<AddUserResult> addUser({
    required String email,
    required String password,
  }) async {
    try {
      if (await getUserByEmail(email) != null)
        return AddUserResult.alreadyExists;
      if (userCount >= kMaxUserLimit) return AddUserResult.limitReached;
      await _userDataBox.add(UserDataHive(
        email: email.trim(),
        password: password,
        createdAt: DateTime.now(),
      ));
      return AddUserResult.success;
    } catch (_) {
      return AddUserResult.alreadyExists;
    }
  }

  Future<UserDataHive?> getUserByEmail(String email) async {
    try {
      return _userDataBox.values.firstWhere(
            (u) => u.email?.toLowerCase() == email.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> validateUser({
    required String email,
    required String password,
  }) async {
    try {
      final user = await getUserByEmail(email);
      if (user == null) return false;
      return user.password == password;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteUser({required String email}) async {
    try {
      final user = _userDataBox.values.firstWhere(
            (u) => u.email?.toLowerCase() == email.trim().toLowerCase(),
      );
      await user.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> getUserPassword(String email) async {
    final user = await getUserByEmail(email);
    return user?.password;
  }

  Future<bool> updateUserPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final user = _userDataBox.values.firstWhere(
            (u) => u.email?.toLowerCase() == email.trim().toLowerCase(),
      );
      user.password = newPassword;
      await user.save();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<UserDataHive>> getAllUsers() async =>
      _userDataBox.values.cast<UserDataHive>().toList();

  Future<void> clearAllData() async {
    await _patientDataStatusBox.clear();
    await _userDataBox.clear();
    await _adminBox.clear();
  }
}

enum AddUserResult {
  success,
  alreadyExists,
  limitReached,
}