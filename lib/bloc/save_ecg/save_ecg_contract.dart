import 'dart:typed_data';

import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../api/model/ecg_measurements_model.dart';
import '../../service/hive/model/patient_data_hive.dart';

part 'save_ecg_contract.g.dart';

abstract class SaveEcgData implements Built<SaveEcgData, SaveEcgDataBuilder> {
  factory SaveEcgData([void Function(SaveEcgDataBuilder) updates]) =
      _$SaveEcgData;

  SaveEcgData._();

  ScreenState get state;

  Uint8List get ecgImge;

  EcgMeasurements get ecgMeasurements;

  PatientDataHive get patientData;

  String? get errorMessage;
}

abstract class SaveEcgEvent {}

class InitSaveEcgEvent extends SaveEcgEvent {
  final Uint8List ecgImage;
  final PatientDataHive patientData;

  InitSaveEcgEvent({required this.patientData, required this.ecgImage});
}

class SaveEcgTapEvent extends SaveEcgEvent {}

class UpdateSaveEcgState extends SaveEcgEvent {
  final SaveEcgData state;

  UpdateSaveEcgState(this.state);
}
