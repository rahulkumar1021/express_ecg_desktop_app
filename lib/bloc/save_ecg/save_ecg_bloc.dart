import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../api/model/ecg_measurements_model.dart';
import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/ecg_device/ecg_device_service.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../../service/multipara/express_ecg_service.dart';
import 'save_ecg_contract.dart';

class SaveEcgBloc extends BaseBloc<SaveEcgEvent, SaveEcgData> {
  SaveEcgBloc(this._expressECGService, this._ecgDeviceService)
      : super(initState) {
    on<InitSaveEcgEvent>(_initSaveEcgEvent);
    on<SaveEcgTapEvent>(_saveEcgTapEvent);
    on<UpdateSaveEcgState>((event, emit) => emit(event.state));
  }

  final ExpressECGService _expressECGService;
  final EcgDeviceService _ecgDeviceService;

  static SaveEcgData get initState => (SaveEcgDataBuilder()
        ..state = ScreenState.loading
        ..ecgImge = Uint8List(0)
        ..rawEcg = []
        ..ecgMeasurements = const EcgMeasurements()
        ..patientData = PatientDataHive()
        ..errorMessage = '')
      .build();

  void _initSaveEcgEvent(InitSaveEcgEvent event, __) =>
      add(UpdateSaveEcgState(state.rebuild((u) => u
        ..ecgImge = event.ecgImage
        ..state = ScreenState.content
        ..rawEcg = event.rawEcg
        ..patientData = event.patientData
        ..ecgMeasurements =
            EcgMeasurements.fromMap(_ecgDeviceService.measurements))));

  Future<void> _saveEcgTapEvent(_, __) async {
    try {
      final userData = _expressECGService.offlinePatientDataHive;
      userData!
        ..hr = state.ecgMeasurements.hr.toString()
        ..pr = state.ecgMeasurements.pr.toString()
        ..st = state.ecgMeasurements.st.toString()
        ..rr = state.ecgMeasurements.rr.toString()
        ..qt = state.ecgMeasurements.qt.toString()
        ..qtc = state.ecgMeasurements.qtc.toString()
        ..qrs = state.ecgMeasurements.qrs.toString()
        ..pxis = state.ecgMeasurements.pAxis.toString()
        ..qxis = state.ecgMeasurements.qrsAxis.toString()
        ..txis = state.ecgMeasurements.tAxis.toString()
        ..dateTime = DateTime.now()
        ..reportedPatient = true
        ..ecgImage = state.ecgImge;
      await userData.save();
      await _saveFilesToDownloads(userData);

      dispatchViewEvent(DisplayMessage(
          message: AppLocalization.currentLocalization().ecgSavedSuccessfully,
          type: DisplayMessageType.toast));
      dispatchViewEvent(NavigateScreen(AppRoutes.homeScreen));
    } catch (e) {
      dispatchViewEvent(DisplayMessage(
          message: 'Error saving ECG: $e', type: DisplayMessageType.toast));
    }
  }

  Future<void> _saveFilesToDownloads(PatientDataHive userData) async {
    try {
      Directory? downloadsDir;
      if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null) {
          downloadsDir = Directory(path.join(userProfile, 'Downloads'));
        }
      } else {
        downloadsDir = await getDownloadsDirectory();
      }

      if (downloadsDir == null || !await downloadsDir.exists()) {
        throw Exception('Downloads directory not found');
      }
      final now = DateTime.now();
      final dateStr = '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
      final fName = userData.fName?.trim() ?? '';
      final lName = userData.lName?.trim() ?? '';
      final nameParts = [fName, lName].where((name) => name.isNotEmpty).toList();
      final patientName = nameParts.isNotEmpty
          ? nameParts.join('_').replaceAll(' ', '_')
          : 'patient';

      final folderName = '${patientName}_$dateStr';
      final patientFolder = Directory(path.join(downloadsDir.path, folderName));
      if (!await patientFolder.exists()) {
        await patientFolder.create(recursive: true);
      }
      final baseFileName = patientName;
      final imageFile = File(path.join(patientFolder.path, '$baseFileName.jpg'));
      await imageFile.writeAsBytes(state.ecgImge);
      final textContent = _createMeasurementsText(userData);
      final textFile = File(path.join(patientFolder.path, '${baseFileName}_MS.txt'));
      await textFile.writeAsString(textContent);
      final integerValues = state.rawEcg.map((line) {
        return line.split(',').map((value) {
          return double.parse(value.trim()).toInt().toString();
        }).join(',');
      }).toList();
      final rawFile =
      File(path.join(patientFolder.path, '${baseFileName}_RAW_ECG.txt'));
      await rawFile.writeAsString(integerValues.join('\n'));
      debugPrint('Files saved to: ${patientFolder.path}');
    } catch (e) {
      debugPrint('Error saving files: $e');
      rethrow;
    }
  }

  String _createMeasurementsText(PatientDataHive userData) =>
      '''${state.ecgMeasurements.hr}
          ${state.ecgMeasurements.st}
          ${state.ecgMeasurements.rr}
          ${state.ecgMeasurements.pr}
          ${state.ecgMeasurements.qt}
          ${state.ecgMeasurements.qtc}
          ${state.ecgMeasurements.qrs}
          ${state.ecgMeasurements.pAxis}
          ${state.ecgMeasurements.qrsAxis}
          ${state.ecgMeasurements.tAxis}
          0
          0
          0
       ''';
}
