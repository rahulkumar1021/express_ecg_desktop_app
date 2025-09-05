import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/routes.dart';
import '../../service/hive/hive_service.dart';
import 'reported_patient_contract.dart';

class ReportedPatientBloc
    extends BaseBloc<ReportedPatientEvent, ReportedPatientData> {
  ReportedPatientBloc(this._hiveService) : super(initState) {
    on<InitReportedPatientEvent>(_initReportedPatientEvent);
    on<RemovePatientEvent>(_removePatientEvent);
    on<RemovePatientYesEvent>(_removePatientYesEvent);
    on<SearchTextChangesEvent>(_searchTextChangesEvent);
    on<OnPatientTapEvent>(_onPatientTapEvent);
    on<UpdateReportedPatientState>((event, emit) => emit(event.state));
  }

  final HiveService _hiveService;

  static ReportedPatientData get initState => (ReportedPatientDataBuilder()
        ..state = ScreenState.loading
        ..reportedPatientList = []
        ..searchText = ''
        ..errorMessage = '')
      .build();

  void _initReportedPatientEvent(_, __) async {
    final offlineData = await _hiveService.getPatientData();
    final filteredOfflineData = offlineData!
        .where((patient) => patient.reportedPatient == true)
        .toList()
        .reversed
        .toList();
    add(UpdateReportedPatientState(state.rebuild((u) => u
      ..state = ScreenState.content
      ..reportedPatientList = filteredOfflineData)));
  }

  void _searchTextChangesEvent(SearchTextChangesEvent event, _) {
    final searchText = event.searchText.toLowerCase();
    final filteredPatientList = state.reportedPatientList
        .map((patient) {
          final isVisible = patient.fName!.toLowerCase().contains(searchText) ||
              patient.lName!.toLowerCase().contains(searchText);
          patient.isVisible = isVisible;
          return patient;
        })
        .toList()
        .reversed
        .toList();
    add(UpdateReportedPatientState(state.rebuild((u) => u
      ..reportedPatientList = filteredPatientList
      ..searchText = event.searchText)));
  }

  void _removePatientEvent(RemovePatientEvent event, __) => dispatchViewEvent(
      NavigateScreen(AppRoutes.removePatientConfirmationDialog,
          data: event.offlinePatientData));

  void _removePatientYesEvent(RemovePatientYesEvent event, __) {
    _hiveService.removePatientData(
        patientDataHive: event.offlinePatientData);
    add(InitReportedPatientEvent());
  }

  void _onPatientTapEvent(OnPatientTapEvent event, _) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.reportedPatientPDFListScreen,
          data: event.reportedPatientData));
}
