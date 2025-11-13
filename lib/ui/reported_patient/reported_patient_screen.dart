import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:gap/gap.dart';

import '../../bloc/reported_patient/reported_patient_bloc.dart';
import '../../bloc/reported_patient/reported_patient_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../common/calender_view.dart';
import '../common/common_app_bar.dart';
import '../common/confirmation_alert_dialog.dart';
import '../common/empty_data.dart';
import '../common/patient_list_view.dart';
import '../common/search_patient_view.dart';
import '../full_screen_error/full_screen_error.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';
import 'date_selection_view.dart';
import 'generate_pdf.dart';

class ReportedPatientScreen extends StatefulWidget {
  const ReportedPatientScreen({super.key});

  @override
  State<ReportedPatientScreen> createState() => _ReportedPatientScreenState();
}

class _ReportedPatientScreenState
    extends BaseState<ReportedPatientBloc, ReportedPatientScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitReportedPatientEvent());
  }

  @override
  Widget build(_) {
    return Scaffold(
        backgroundColor: AppColors.white,
        appBar: CommonAppBar(
          title: AppLocalization.currentLocalization().reportedPatient,
          hideLeading: false,
          actions: [
            SearchPatientView(
                textChanged: (String text) =>
                    bloc.add(SearchTextChangesEvent(searchText: text))),
            const Gap(Dimens.spaceLarge)
          ],
        ),
        body: SafeArea(
            child: BlocProvider<ReportedPatientBloc>(
                create: (_) => bloc,
                child: BlocBuilder<ReportedPatientBloc, ReportedPatientData>(
                    builder: (_, __) => _MainContent(bloc: bloc)))));
  }

  @override
  void onViewEvent(ViewAction event) {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        buildHandleMessage(event as DisplayMessage);
      case const (NavigateScreen):
        buildHandleActionEvent(event as NavigateScreen);
    }
  }

  void buildHandleMessage(DisplayMessage displayMessage) {
    final message = displayMessage.message;
    final type = displayMessage.type;
    switch (type) {
      case DisplayMessageType.toast:
        context.showToast(AppToast(message: message!));
      case DisplayMessageType.dialog:
        final bool isStartDate = displayMessage.data;
        _showDateSelectionDialog(
            bloc.state.startDate!, bloc.state.endDate!, isStartDate);
      default:
        break;
    }
  }

  void _showDateSelectionDialog(
      DateTime startDate, DateTime endDate, bool isStartDate) async {
    var data = await pickDateDialog(
        context: context,
        initialDate: isStartDate ? startDate : endDate,
        firstDate: isStartDate ? globalFirstDate : startDate);
    if (data != null) {
      bloc.add(DateChangedEvent(
          startDate: isStartDate ? data : startDate,
          endDate: isStartDate
              ? endDate.isBefore(data)
                  ? DateTime.now()
                  : endDate
              : data));
    }
  }

  void buildHandleActionEvent(NavigateScreen screen) async {
    switch (screen.target) {
      case AppRoutes.reportedPatientPDFListScreen:
        final offlinePatientData = screen.data as PatientDataHive;
        final data = await generatePDF(patientData: offlinePatientData);
        navigatorKey.currentContext?.push(
          settings: RouteSettings(
            name: screen.target,
          ),
          builder: (context) => PDFViewerScreen(
              file: data,
              fileName:
                  '${offlinePatientData.fName} ${offlinePatientData.lName}'),
        );

      case AppRoutes.removePatientConfirmationDialog:
        final offlinePatientData = screen.data as PatientDataHive;
        _presentRemovePatientConfirmationDialog(
            offlinePatientData: offlinePatientData);
    }
  }

  void _presentRemovePatientConfirmationDialog(
          {required PatientDataHive offlinePatientData}) async =>
      await showDialog(
        context: context,
        builder: (_) => ConfirmationAlertDialog(
            message: AppLocalization.currentLocalization()
                .areYouSureYouWantRemovePatient,
            positiveButtonTitle: AppLocalization.currentLocalization().yes,
            negativeButtonTitle: AppLocalization.currentLocalization().no,
            onPositiveTap: () => bloc.add(
                RemovePatientYesEvent(offlinePatientData: offlinePatientData))),
      );
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final ReportedPatientBloc bloc;

  @override
  Widget build(_) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const AppLoader();
      case ScreenState.content:
        return _ReportedPatientListView(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage!, onRetryTap: () {});
    }
  }
}

class _ReportedPatientListView extends StatelessWidget {
  const _ReportedPatientListView({required this.bloc});

  final ReportedPatientBloc bloc;

  @override
  Widget build(_) {
    return Padding(
      padding: const EdgeInsets.all(Dimens.padding2xSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DateSelectionView(
            endDateString: bloc.state.endDateString!,
            startDateString: bloc.state.startDateString!,
            onRefreshButtonTap: () => bloc.add(PageRefreshEvent()),
            onStartCalenderViewTap: () =>
                bloc.add(DateTapEvent(isStartDate: true)),
            onEndCalenderViewTap: () =>
                bloc.add(DateTapEvent(isStartDate: false)),
          ),
          Visibility(
              visible: !bloc.state.reportedPatientList
                  .any((ipdData) => ipdData.isVisible),
              child: const Spacer()),
          bloc.state.reportedPatientList.any((ipdData) => ipdData.isVisible)
              ? PatientListView(
                  patientData: bloc.state.reportedPatientList,
                  onPatientTap: (PatientDataHive patientDataHive) => bloc.add(
                      OnPatientTapEvent(reportedPatientData: patientDataHive)),
                  onRemovePatient: (PatientDataHive patientDataHive) =>
                      bloc.add(RemovePatientEvent(
                          offlinePatientData: patientDataHive)),
                  isRegisteredPatient: false)
              : const EmptyDataContent(),
          Visibility(
              visible: !bloc.state.reportedPatientList
                  .any((ipdData) => ipdData.isVisible),
              child: const Spacer()),
        ],
      ),
    );
  }
}
