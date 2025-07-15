import 'package:flutter/material.dart' as material;
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../core/utils/enum.dart';
import '../../service/hive/model/patient_data_hive.dart';

part 'patient_registration_contract.g.dart';

abstract class PatientRegistrationData
    implements Built<PatientRegistrationData, PatientRegistrationDataBuilder> {
  factory PatientRegistrationData(
          [void Function(PatientRegistrationDataBuilder) updates]) =
      _$PatientRegistrationData;

  PatientRegistrationData._();

  ScreenState get state;

  String? get errorMessage;

  material.TextEditingController? get textControllerDateOfBirth;

  material.TextEditingController? get textControllerAge;

  PatientDataHive get patientData;

  TitleEnum? get selectedTitle;

  GenderEnum? get selectedGender;
}

abstract class PatientRegistrationEvent {}

class InitPatientRegistrationEvent extends PatientRegistrationEvent {}

class SubmitButtonEvent extends PatientRegistrationEvent {}

class SelectTitleEvent extends PatientRegistrationEvent {
  final TitleEnum title;

  SelectTitleEvent({required this.title});
}

class SelectGenderEvent extends PatientRegistrationEvent {
  final GenderEnum gender;

  SelectGenderEvent({required this.gender});
}

class DateOfBirthChangedEvent extends PatientRegistrationEvent {
  final String dateOfBirth;

  DateOfBirthChangedEvent({required this.dateOfBirth});
}

class AgeChangedEvent extends PatientRegistrationEvent {
  final String age;

  AgeChangedEvent({required this.age});
}

class CommonPatientRegistrationEvent extends PatientRegistrationEvent {
  final PatientRegistrationEventType patientRegistrationEventType;
  final String value;

  CommonPatientRegistrationEvent(
      {required this.value, required this.patientRegistrationEventType});
}

class UpdatePatientRegistrationState extends PatientRegistrationEvent {
  final PatientRegistrationData state;

  UpdatePatientRegistrationState(this.state);
}
