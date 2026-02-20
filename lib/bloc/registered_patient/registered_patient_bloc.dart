import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/routes.dart';
import '../../service/hive/hive_service.dart';
import '../../service/multipara/express_ecg_service.dart';
import 'registered_patient_contract.dart';

class RegisteredPatientBloc
    extends BaseBloc<RegisteredPatientEvent, RegisteredPatientData> {
  RegisteredPatientBloc(this._hiveService, this._multiparaService)
      : super(initState) {
    on<InitRegisteredPatientEvent>(_initRegisteredPatientEvent);
    on<RemovePatientEvent>(_removePatientEvent);
    on<RemovePatientYesEvent>(_removePatientYesEvent);
    on<SearchTextChangesEvent>(_searchTextChangesEvent);
    on<CaptureMultiparaEvent>(_captureMultiparaEvent);
    on<UpdateRegisteredPatientState>((event, emit) => emit(event.state));
  }

  static RegisteredPatientData get initState => (RegisteredPatientDataBuilder()
        ..state = ScreenState.loading
        ..patientDataContentState = ScreenState.empty
        ..stateRegisteredPatientList = ScreenState.loading
        ..offlinePatientList = []
        ..searchText = ''
        ..errorMessage = '')
      .build();
  final ExpressECGService _multiparaService;
  final HiveService _hiveService;

  void _initRegisteredPatientEvent(_, __) async {
    final offlineData = await _hiveService.getPatientData();
    final filteredOfflineData = offlineData!
        .where((patient) => patient.reportedPatient == false)
        .toList()
        .reversed
        .map((patient) {
      patient.isVisible = true;
      return patient;
    }).toList();
    add(UpdateRegisteredPatientState(state.rebuild((u) => u
      ..state = ScreenState.content
      ..offlinePatientList = filteredOfflineData)));
  }

  void _searchTextChangesEvent(SearchTextChangesEvent event, _) {
    final searchText = event.searchText.toLowerCase();
    final filteredPatientList = state.offlinePatientList
        .map((patient) {
          final isVisible = patient.fName!.toLowerCase().contains(searchText) ||
              (patient.mName?.toLowerCase().contains(searchText) ?? false) ||
              patient.lName!.toLowerCase().contains(searchText);
          patient.isVisible = isVisible;
          return patient;
        })
        .toList()
        .reversed
        .toList();
    add(UpdateRegisteredPatientState(state.rebuild((u) => u
      ..offlinePatientList = filteredPatientList
      ..searchText = event.searchText)));
  }

  void _removePatientEvent(RemovePatientEvent event, __) => dispatchViewEvent(
      NavigateScreen(AppRoutes.removePatientConfirmationDialog,
          data: event.offlinePatientData));

  void _captureMultiparaEvent(CaptureMultiparaEvent event, __) {
    _multiparaService.offlinePatientDataHive = event.offlinePatientData;
    dispatchViewEvent(NavigateScreen(AppRoutes.selectDeviceScreen,
        data: event.offlinePatientData));
  }

  void _removePatientYesEvent(RemovePatientYesEvent event, __) {
    _hiveService.removePatientData(patientDataHive: event.offlinePatientData);
    add(InitRegisteredPatientEvent());
  }
}
