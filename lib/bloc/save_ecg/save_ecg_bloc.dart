import 'package:flutter/foundation.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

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
        ..ecgMeasurements = const EcgMeasurements()
        ..patientData = PatientDataHive()
        ..errorMessage = '')
      .build();

  void _initSaveEcgEvent(InitSaveEcgEvent event, __) =>
      add(UpdateSaveEcgState(state.rebuild((u) => u
        ..ecgImge = event.ecgImage
        ..state = ScreenState.content
        ..patientData = event.patientData
        ..ecgMeasurements =
            EcgMeasurements.fromMap(_ecgDeviceService.measurements))));

  void _saveEcgTapEvent(_, __) {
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
    userData.save();
    dispatchViewEvent(DisplayMessage(
        message: AppLocalization.currentLocalization().ecgSavedSuccessfully,
        type: DisplayMessageType.toast));
    dispatchViewEvent(NavigateScreen(AppRoutes.homeScreen));
  }
}
