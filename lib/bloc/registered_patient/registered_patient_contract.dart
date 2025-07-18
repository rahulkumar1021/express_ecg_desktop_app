import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../service/hive/model/patient_data_hive.dart';

part 'registered_patient_contract.g.dart';

abstract class RegisteredPatientData
    implements Built<RegisteredPatientData, RegisteredPatientDataBuilder> {
  factory RegisteredPatientData(
          [void Function(RegisteredPatientDataBuilder) updates]) =
      _$RegisteredPatientData;

  RegisteredPatientData._();

  ScreenState get state;

  ScreenState get patientDataContentState;

  ScreenState get stateRegisteredPatientList;

  String? get errorMessage;

  String? get searchText;

  List<PatientDataHive> get offlinePatientList;
}

abstract class RegisteredPatientEvent {}

class InitRegisteredPatientEvent extends RegisteredPatientEvent {}

class RemovePatientYesEvent extends RegisteredPatientEvent {
  final PatientDataHive offlinePatientData;

  RemovePatientYesEvent({required this.offlinePatientData});
}

class SearchTextChangesEvent extends RegisteredPatientEvent {
  final String searchText;

  SearchTextChangesEvent({required this.searchText});
}

class CaptureMultiparaEvent extends RegisteredPatientEvent {
  final PatientDataHive offlinePatientData;

  CaptureMultiparaEvent({required this.offlinePatientData});
}

class RemovePatientEvent extends RegisteredPatientEvent {
  final PatientDataHive offlinePatientData;

  RemovePatientEvent({required this.offlinePatientData});
}

class UpdateRegisteredPatientState extends RegisteredPatientEvent {
  final RegisteredPatientData state;

  UpdateRegisteredPatientState(this.state);
}
