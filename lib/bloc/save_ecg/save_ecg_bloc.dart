import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../api/model/ecg_measurements_model.dart';
import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/ecg_device/ecg_android_device_service.dart';
import '../../service/ecg_device/ecg_device_service.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../../service/multipara/express_ecg_service.dart';
import 'save_ecg_contract.dart';

class SaveEcgBloc extends BaseBloc<SaveEcgEvent, SaveEcgData> {
  SaveEcgBloc(this._expressECGService, this._ecgDeviceService,
      this._ecgAndroidDeviceService)
      : super(initState) {
    on<InitSaveEcgEvent>(_initSaveEcgEvent);
    on<SaveEcgTapEvent>(_saveEcgTapEvent);
    on<ECGImageTapEvent>(_eCGImageTapEvent);
    on<UpdateSaveEcgState>((event, emit) => emit(event.state));
  }

  final ExpressECGService _expressECGService;
  final EcgDeviceService _ecgDeviceService;
  final EcgAndroidDeviceService _ecgAndroidDeviceService;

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
        ..rawEcg = event.rawEcg
        ..deviceID = event.deviceID
        ..patientData = event.patientData
        ..measurementsModel = _ecgAndroidDeviceService.measurementsModel
        ..ecgMeasurements =
            EcgMeasurements.fromMap(_ecgDeviceService.measurements)
        ..state = ScreenState.content)));

  Future<void> _saveEcgTapEvent(_, __) async {
    try {
      final userData = _expressECGService.offlinePatientDataHive;
      userData!
        ..hr = Platform.isWindows
            ? state.ecgMeasurements.hr.toString()
            : state.measurementsModel![0].value
        ..pr = Platform.isWindows
            ? state.ecgMeasurements.pr.toString()
            : state.measurementsModel![1].value
        ..st = Platform.isWindows
            ? state.ecgMeasurements.st.toString()
            : state.measurementsModel![2].value
        ..rr = Platform.isWindows
            ? state.ecgMeasurements.rr.toString()
            : state.measurementsModel![3].value
        ..qt = Platform.isWindows
            ? state.ecgMeasurements.qt.toString()
            : state.measurementsModel![4].value
        ..qtc = Platform.isWindows
            ? state.ecgMeasurements.qtc.toString()
            : state.measurementsModel![5].value
        ..qrs = Platform.isWindows
            ? state.ecgMeasurements.qrs.toString()
            : state.measurementsModel![8].value
        ..pxis = Platform.isWindows
            ? state.ecgMeasurements.pAxis.toString()
            : state.measurementsModel![7].value
        ..qxis = Platform.isWindows
            ? state.ecgMeasurements.qrsAxis.toString()
            : state.measurementsModel![6].value
        ..txis = Platform.isWindows
            ? state.ecgMeasurements.tAxis.toString()
            : state.measurementsModel![9].value
        ..dateTime = DateTime.now()
        ..reportedPatient = true
        ..deviceId = state.deviceID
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

  void _eCGImageTapEvent(ECGImageTapEvent event, __) => dispatchViewEvent(
      NavigateScreen(AppRoutes.ecgImageDialog, data: event.ecgImage));

  Future<void> _saveFilesToDownloads(PatientDataHive userData) async {
    try {
      Directory appDir;

      if (Platform.isWindows) {
        appDir = Directory('C:\\ExpressECG');
      } else if (Platform.isAndroid) {
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          final externalDir = await getExternalStorageDirectory();
          if (externalDir == null) {
            throw Exception('External storage not found');
          }
          appDir = Directory(path.join(externalDir.path, 'ExpressECG'));
        } else {
          appDir = Directory(path.join(downloadsDir.path, 'ExpressECG'));
        }
      } else if (Platform.isIOS) {
        final documentsDir = await getApplicationDocumentsDirectory();
        appDir = Directory(path.join(documentsDir.path, 'ExpressECG'));
      } else if (Platform.isMacOS) {
        final documentsDir = await getApplicationDocumentsDirectory();
        appDir = Directory(path.join(documentsDir.path, 'ExpressECG'));
      } else if (Platform.isLinux) {
        final documentsDir = await getApplicationDocumentsDirectory();
        appDir = Directory(path.join(documentsDir.path, 'ExpressECG'));
      } else {
        final documentsDir = await getApplicationDocumentsDirectory();
        appDir = Directory(path.join(documentsDir.path, 'ExpressECG'));
      }

      if (!await appDir.exists()) {
        await appDir.create(recursive: true);
      }

      final now = DateTime.now();
      final dateStr =
          '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
      final timeStr =
          '${now.hour.toString().padLeft(2, '0')}-${now.minute.toString().padLeft(2, '0')}-${now.second.toString().padLeft(2, '0')}';
      final fName = userData.fName?.trim() ?? '';
      final lName = userData.lName?.trim() ?? '';
      final nameParts =
          [fName, lName].where((name) => name.isNotEmpty).toList();
      final patientName = nameParts.isNotEmpty
          ? nameParts.join('_').replaceAll(' ', '_')
          : 'patient';

      final folderName = '${patientName}_${dateStr}_$timeStr';
      final patientFolder = Directory(path.join(appDir.path, folderName));

      if (!await patientFolder.exists()) {
        await patientFolder.create(recursive: true);
      }

      final baseFileName = patientName;

      final imageFile =
          File(path.join(patientFolder.path, '$baseFileName.jpg'));
      await imageFile.writeAsBytes(state.ecgImge);

      final textContent = _createMeasurementsText(userData);
      final textFile =
          File(path.join(patientFolder.path, '${baseFileName}_MS.txt'));
      await textFile.writeAsString(textContent);

      final integerValues = state.rawEcg.map((line) {
        return line.split(',').map((value) {
          return double.parse(value.trim()).toInt().toString();
        }).join(',');
      }).toList();
      final rawFile =
          File(path.join(patientFolder.path, '${baseFileName}_RAW_ECG.txt'));
      await rawFile.writeAsString(integerValues.join('\n'));

      String platformName = '';
      if (Platform.isWindows) {
        platformName = 'Windows';
      } else if (Platform.isAndroid) {
        platformName = 'Android';
      } else if (Platform.isIOS) {
        platformName = 'iOS';
      } else if (Platform.isMacOS) {
        platformName = 'macOS';
      } else if (Platform.isLinux) {
        platformName = 'Linux';
      } else {
        platformName = 'Unknown';
      }

      debugPrint('[$platformName] Files saved to: ${patientFolder.path}');
    } catch (e) {
      debugPrint('Error saving files: $e');
      rethrow;
    }
  }

  String _createMeasurementsText(PatientDataHive userData) =>
      '''${Platform.isWindows ? state.ecgMeasurements.hr : state.measurementsModel![0].value}
          ${Platform.isWindows ? state.ecgMeasurements.st : state.measurementsModel![2].value}
          ${Platform.isWindows ? state.ecgMeasurements.rr : state.measurementsModel![3].value}
          ${Platform.isWindows ? state.ecgMeasurements.pr : state.measurementsModel![1].value}
          ${Platform.isWindows ? state.ecgMeasurements.qt : state.measurementsModel![4].value}
          ${Platform.isWindows ? state.ecgMeasurements.qtc : state.measurementsModel![5].value}
          ${Platform.isWindows ? state.ecgMeasurements.qrs : state.measurementsModel![8].value}
          ${Platform.isWindows ? state.ecgMeasurements.pAxis : state.measurementsModel![7].value}
          ${Platform.isWindows ? state.ecgMeasurements.qrsAxis : state.measurementsModel![6].value}
          ${Platform.isWindows ? state.ecgMeasurements.tAxis : state.measurementsModel![9].value}
          0
          0
          0
       ''';
}
