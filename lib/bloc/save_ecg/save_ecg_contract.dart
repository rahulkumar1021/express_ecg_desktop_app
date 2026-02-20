import 'dart:typed_data';

import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../api/measurement_model.dart';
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

  List<MeasurementsModel>? get measurementsModel;

  PatientDataHive get patientData;

  String? get errorMessage;

  String? get deviceID;

  List<String> get rawEcg;
}

abstract class SaveEcgEvent {}

class InitSaveEcgEvent extends SaveEcgEvent {
  final Uint8List ecgImage;
  final PatientDataHive patientData;
  final String deviceID;
  final List<String> rawEcg;

  InitSaveEcgEvent({required this.patientData, required this.ecgImage,required this.rawEcg,required this.deviceID});
}

class SaveEcgTapEvent extends SaveEcgEvent {}

class ECGImageTapEvent extends SaveEcgEvent {
  final Uint8List ecgImage;

  ECGImageTapEvent({required this.ecgImage});
}


class UpdateSaveEcgState extends SaveEcgEvent {
  final SaveEcgData state;

  UpdateSaveEcgState(this.state);
}
