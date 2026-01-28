import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:sizer/sizer.dart';

import '../../bloc/registered_patient/registered_patient_bloc.dart';
import '../../bloc/registered_patient/registered_patient_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../common/common_app_bar.dart';
import '../common/confirmation_alert_dialog.dart';
import '../common/empty_data.dart';
import '../common/patient_list_view.dart';
import '../common/search_patient_view.dart';
import '../ecg_capture/ecg_capture_screen.dart';

class RegisteredPatientScreen extends StatefulWidget {
  const RegisteredPatientScreen({super.key});

  @override
  State<RegisteredPatientScreen> createState() =>
      _RegisteredPatientScreenState();
}

class _RegisteredPatientScreenState
    extends BaseState<RegisteredPatientBloc, RegisteredPatientScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    bloc.add(InitRegisteredPatientEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
        appBar: CommonAppBar(
          title: AppLocalization.currentLocalization().registeredPatient,
          hideLeading: false,
          actions: [
            SearchPatientView(
                textChanged: (String text) =>
                    bloc.add(SearchTextChangesEvent(searchText: text))),
            SizedBox(width: 2.w)
          ],
        ),
        body: SafeArea(
            child: BlocProvider<RegisteredPatientBloc>(
                create: (BuildContext context) => bloc,
                child:
                    BlocBuilder<RegisteredPatientBloc, RegisteredPatientData>(
                        builder: (_, __) =>
                            _RegisteredPatientMainContent(bloc: bloc)))));
  }

  @override
  void dispose() {
    context.hideKeyboard();
    super.dispose();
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
        showDialog(
          context: context,
          builder: (_) => ConfirmationAlertDialog(
            message: message ?? '',
            positiveButtonTitle:
                AppLocalization.currentLocalization().ok.toUpperCase(),
          ),
        );
      default:
        break;
    }
  }

  void buildHandleActionEvent(NavigateScreen screen) {
    switch (screen.target) {
      case AppRoutes.removePatientConfirmationDialog:
        final offlinePatientData = screen.data as PatientDataHive;
        _presentRemovePatientConfirmationDialog(
            offlinePatientData: offlinePatientData);
      case AppRoutes.selectDeviceScreen:
        final data = screen.data as PatientDataHive;
        navigatorKey.currentContext?.push(
            settings: RouteSettings(name: screen.target),
            builder: (context) => ECGCaptureScreen(patientData: data));
    }
  }

  Future<void> _presentRemovePatientConfirmationDialog(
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

class _RegisteredPatientMainContent extends StatelessWidget {
  const _RegisteredPatientMainContent({required this.bloc});

  final RegisteredPatientBloc bloc;

  @override
  Widget build(_) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const Center(child: AppLoader());
      case ScreenState.content:
        return _RegisteredPatientContent(bloc: bloc);
      default:
        return const Center(child: CircularProgressIndicator());
    }
  }
}

class _RegisteredPatientContent extends StatelessWidget {
  const _RegisteredPatientContent({required this.bloc});

  final RegisteredPatientBloc bloc;

  @override
  Widget build(_) {
    return bloc.state.offlinePatientList.any((ipdData) => ipdData.isVisible)
        ? ResponsivePatientListView(
            patientData: bloc.state.offlinePatientList,
            onPatientTap: (PatientDataHive offlinePatientDataHive) => bloc.add(
                CaptureMultiparaEvent(
                    offlinePatientData: offlinePatientDataHive)),
            onRemovePatient: (PatientDataHive offlinePatientDataHive) =>
                bloc.add(RemovePatientEvent(
                    offlinePatientData: offlinePatientDataHive)),
            isRegisteredPatient: true)
        : const EmptyDataContent();
  }
}

class ResponsivePatientListView extends StatelessWidget {
  final List<PatientDataHive> patientData;
  final Function(PatientDataHive) onPatientTap;
  final Function(PatientDataHive) onRemovePatient;
  final bool isRegisteredPatient;

  const ResponsivePatientListView({
    super.key,
    required this.patientData,
    required this.onPatientTap,
    required this.onRemovePatient,
    required this.isRegisteredPatient,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final isDesktop = width > 600;
        final isLandscape = width > height;
        double cardWidth;

        if (isDesktop || (isLandscape && width > 800)) {

          cardWidth = (width - (5 * 2.h)) / 3;
        } else if (isLandscape || width > 500) {
          cardWidth = (width - (4 * 1.h)) / 1;
        } else if (width > 400) {
          cardWidth = (width - (3 * 2.h)) / 2;
        } else {
          cardWidth = width - (2 * 2.h);
        }

        return Container(
          padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.h),
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 2.h,
              runSpacing: 2.h,
              children: patientData
                  .where((patient) => patient.isVisible)
                  .map((patient) => SizedBox(
                        width: cardWidth,
                        child: PatientDetailContainer(
                          offlinePatientData: patient,
                          onPatientTap: onPatientTap,
                          onRemovePatient: onRemovePatient,
                          isRegisteredPatient: isRegisteredPatient,
                        ),
                      ))
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
