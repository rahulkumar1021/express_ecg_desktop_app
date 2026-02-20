import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../service/hive/model/patient_data_hive.dart';


part 'reported_patient_contract.g.dart';

abstract class ReportedPatientData
    implements Built<ReportedPatientData, ReportedPatientDataBuilder> {
  factory ReportedPatientData(
          [void Function(ReportedPatientDataBuilder) updates]) =
      _$ReportedPatientData;

  ReportedPatientData._();

  ScreenState get state;

  String? get searchText;

  List<PatientDataHive> get reportedPatientList;

  DateTime? get startDate;

  String? get startDateString;

  DateTime? get endDate;

  String? get endDateString;

  bool? get isStartDate;

  String? get errorMessage;

  String? get userName;
}

abstract class ReportedPatientEvent {}

class InitReportedPatientEvent extends ReportedPatientEvent {}

class OnPatientTapEvent extends ReportedPatientEvent {
  final PatientDataHive reportedPatientData;

  OnPatientTapEvent({required this.reportedPatientData});
}

class PageRefreshEvent extends ReportedPatientEvent {}

class DateChangedEvent extends ReportedPatientEvent {
  final DateTime startDate;
  final DateTime endDate;

  DateChangedEvent({required this.startDate, required this.endDate});
}
class DateTapEvent extends ReportedPatientEvent {
  final bool isStartDate;

  DateTapEvent({required this.isStartDate});
}

class SearchTextChangesEvent extends ReportedPatientEvent {
  final String searchText;

  SearchTextChangesEvent({required this.searchText});
}

class RemovePatientEvent extends ReportedPatientEvent {
  final PatientDataHive offlinePatientData;

  RemovePatientEvent({required this.offlinePatientData});
}

class RemovePatientYesEvent extends ReportedPatientEvent {
  final PatientDataHive offlinePatientData;

  RemovePatientYesEvent({required this.offlinePatientData});
}

class UpdateReportedPatientState extends ReportedPatientEvent {
  final ReportedPatientData state;

  UpdateReportedPatientState(this.state);
}
