import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/routes.dart';
import '../../service/hive/hive_service.dart';
import '../../service/hive/model/patient_data_hive.dart';
import 'reported_patient_contract.dart';

class ReportedPatientBloc
    extends BaseBloc<ReportedPatientEvent, ReportedPatientData> {
  ReportedPatientBloc(this._hiveService) : super(initState) {
    on<InitReportedPatientEvent>(_initReportedPatientEvent);
    on<RemovePatientEvent>(_removePatientEvent);
    on<RemovePatientYesEvent>(_removePatientYesEvent);
    on<SearchTextChangesEvent>(_searchTextChangesEvent);
    on<DateChangedEvent>(_dateChangedEvent);
    on<PageRefreshEvent>(_pageRefreshEvent);
    on<OnPatientTapEvent>(_onPatientTapEvent);
    on<DateTapEvent>(_dateTapEvent);
    on<UpdateReportedPatientState>((event, emit) => emit(event.state));
  }

  final HiveService _hiveService;

  static ReportedPatientData get initState => (ReportedPatientDataBuilder()
    ..state = ScreenState.loading
    ..reportedPatientList = []
    ..startDate = DateTime.now()
    ..startDateString = AppDateUtils.dateToString(DateTime.now())
    ..endDateString = AppDateUtils.dateToString(DateTime.now())
    ..endDate = DateTime.now()
    ..isStartDate = true
    ..searchText = ''
    ..userName = ''
    ..errorMessage = '')
      .build();

  void _initReportedPatientEvent(_, __) async {
    final offlineData = await _hiveService.getPatientData();
    final filteredOfflineData = offlineData!
        .where((patient) => patient.reportedPatient == true)
        .toList()
        .reversed
        .toList();
    final dateFilteredData = _applyDateFilter(filteredOfflineData);
    add(UpdateReportedPatientState(state.rebuild((u) => u
      ..state = ScreenState.content
      ..userName = _hiveService.currentLoggedInEmail ?? ''
      ..reportedPatientList = dateFilteredData)));
  }

  void _dateTapEvent(DateTapEvent event, __) => dispatchViewEvent(
      DisplayMessage(type: DisplayMessageType.dialog, data: event.isStartDate));

  void _pageRefreshEvent(_, __) {
    add(UpdateReportedPatientState(state.rebuild((u) => u
      ..startDate = DateTime.now()
      ..endDate = DateTime.now()
      ..startDateString = AppDateUtils.dateToString(DateTime.now())
      ..endDateString = AppDateUtils.dateToString(DateTime.now()))));
    add(InitReportedPatientEvent());
  }

  void _dateChangedEvent(DateChangedEvent event, __) async {
    final offlineData = await _hiveService.getPatientData();
    final allReportedPatients = offlineData!
        .where((patient) => patient.reportedPatient == true)
        .toList()
        .reversed
        .toList();
    final dateFilteredData = _applyDateFilterWithDates(
        allReportedPatients,
        event.startDate,
        event.endDate
    );
    final filteredData = state.searchText != null && state.searchText!.isNotEmpty
        ? _applySearchFilter(dateFilteredData, state.searchText!)
        : dateFilteredData;

    add(UpdateReportedPatientState(state.rebuild((u) => u
      ..startDate = event.startDate
      ..endDate = event.endDate
      ..startDateString = AppDateUtils.dateToString(event.startDate)
      ..endDateString = AppDateUtils.dateToString(event.endDate)
      ..reportedPatientList = filteredData)));
  }

  void _searchTextChangesEvent(SearchTextChangesEvent event, _) async {
    final offlineData = await _hiveService.getPatientData();
    final allReportedPatients = offlineData!
        .where((patient) => patient.reportedPatient == true)
        .toList()
        .reversed
        .toList();
    final dateFilteredData = _applyDateFilter(allReportedPatients);
    final searchFilteredData = _applySearchFilter(dateFilteredData, event.searchText);

    add(UpdateReportedPatientState(state.rebuild((u) => u
      ..reportedPatientList = searchFilteredData
      ..searchText = event.searchText)));
  }

  List<PatientDataHive> _applyDateFilter(List<PatientDataHive> patients) => _applyDateFilterWithDates(patients, state.startDate!, state.endDate!);

  List<PatientDataHive> _applyDateFilterWithDates(
      List<PatientDataHive> patients,
      DateTime startDate,
      DateTime endDate,
      ) {
    final normalizedStartDate = DateTime(startDate.year, startDate.month, startDate.day);
    final normalizedEndDate = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    return patients.map((patient) {
      if (patient.dateTime != null) {
        final patientDate = patient.dateTime!;
        final normalizedPatientDate = DateTime(
            patientDate.year,
            patientDate.month,
            patientDate.day
        );
        final isInRange = (normalizedPatientDate.isAtSameMomentAs(normalizedStartDate) ||
            normalizedPatientDate.isAfter(normalizedStartDate)) &&
            (normalizedPatientDate.isAtSameMomentAs(normalizedEndDate) ||
                normalizedPatientDate.isBefore(normalizedEndDate));

        patient.isVisible = isInRange;
      } else {
        patient.isVisible = false;
      }
      return patient;
    }).toList();
  }

  List<PatientDataHive> _applySearchFilter(
      List<PatientDataHive> patients,
      String searchText,
      ) {
    final normalizedSearchText = searchText.trim().toLowerCase();

    return patients.map((patient) {
      if (!patient.isVisible) {
        return patient;
      }

      final firstName = patient.fName?.toLowerCase() ?? '';
      final middleName = patient.mName?.toLowerCase() ?? '';
      final lastName = patient.lName?.toLowerCase() ?? '';
      final mobileNumber = patient.mobileNumber ?? '';
      final fullSearchableText = '$firstName $middleName $lastName $mobileNumber';

      final searchTerms = normalizedSearchText
          .split(' ')
          .where((term) => term.isNotEmpty)
          .toList();

      final isVisible = searchTerms.isEmpty ||
          searchTerms.every((term) => fullSearchableText.contains(term));

      patient.isVisible = isVisible;
      return patient;
    }).toList();
  }

  void _removePatientEvent(RemovePatientEvent event, __) => dispatchViewEvent(
      NavigateScreen(AppRoutes.removePatientConfirmationDialog,
          data: event.offlinePatientData));

  void _removePatientYesEvent(RemovePatientYesEvent event, __) {
    _hiveService.removePatientData(patientDataHive: event.offlinePatientData);
    add(InitReportedPatientEvent());
  }

  void _onPatientTapEvent(OnPatientTapEvent event, _) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.reportedPatientPDFListScreen,
          data: event.reportedPatientData));
}