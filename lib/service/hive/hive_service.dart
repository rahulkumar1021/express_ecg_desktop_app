import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants.dart';
import 'model/patient_data_hive.dart';

class HiveService {
  Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    await _openBoxes();
  }

  void _registerAdapters() => Hive.registerAdapter(PatientDataHiveAdapter());

  Future<void> _openBoxes() async =>
      await Hive.openBox<PatientDataHive>(AppConstants.kPatientDataStatusBox);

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
}
