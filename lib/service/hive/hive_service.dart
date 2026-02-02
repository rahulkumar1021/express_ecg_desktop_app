import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants.dart';
import 'model/patient_data_hive.dart';
import 'model/user_data_hive.dart';

class HiveService {
  Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    await _openBoxes();
  }

  void _registerAdapters() {
    Hive.registerAdapter(PatientDataHiveAdapter());
    Hive.registerAdapter(UserDataHiveAdapter());
  }

  Future<void> _openBoxes() async {
    await Hive.openBox<PatientDataHive>(AppConstants.kPatientDataStatusBox);
    await Hive.openBox<UserDataHive>(AppConstants.kUserDataBox);
  }

  Box get _patientDataStatusBox =>
      Hive.box<PatientDataHive>(AppConstants.kPatientDataStatusBox);

  Future<List<PatientDataHive>?> getPatientData() async =>
      _patientDataStatusBox.values
          .map((element) => element as PatientDataHive)
          .toList();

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
        reportedPatient: patientDataHive?.reportedPatient));
    return true;
  }

  Future<bool> removePatientData(
      {required PatientDataHive patientDataHive}) async {
    await _patientDataStatusBox.delete(patientDataHive.key);
    return true;
  }

  Box get _userDataBox => Hive.box<UserDataHive>(AppConstants.kUserDataBox);
  Future<bool> addUser({
    required String email,
    required String password,
  }) async {
    try {
      final existingUser = await getUserByEmail(email);
      if (existingUser != null) {
        return false;
      }
      final user = UserDataHive(
        email: email,
        password: password,
        createdAt: DateTime.now(),
      );
      await _userDataBox.add(user);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<UserDataHive?> getUserByEmail(String email) async {
    try {
      final users = _userDataBox.values
          .map((element) => element as UserDataHive)
          .toList();

      try {
        return users.firstWhere(
              (user) => user.email?.toLowerCase() == email.toLowerCase(),
        );
      } catch (e) {
        return null;
      }
    } catch (e) {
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
    } catch (e) {
      return false;
    }
  }

  Future<List<UserDataHive>> getAllUsers() async {
    return _userDataBox.values
        .map((element) => element as UserDataHive)
        .toList();
  }
}