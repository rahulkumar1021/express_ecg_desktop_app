import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:gap/gap.dart';

import '../../bloc/ecg_capture/ecg_capture_bloc.dart';
import '../../bloc/ecg_capture/ecg_capture_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/colors.dart';
import '../../core/utils/dimens.dart';
import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../full_screen_error/full_screen_error.dart';
import '../save_ecg/save_ecg_screen.dart';

class ECGCaptureScreen extends StatefulWidget {
  final PatientDataHive patientData;
  const ECGCaptureScreen({super.key, required this.patientData});

  @override
  State<ECGCaptureScreen> createState() => _ECGCaptureScreenState();
}

class _ECGCaptureScreenState
    extends BaseState<ECGCaptureBloc, ECGCaptureScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitECGCaptureEvent());
  }

  @override
  void onViewEvent(ViewAction event) async {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        _buildHandleMessage(event as DisplayMessage);
      case const (NavigateScreen):
        _buildHandleActionEvent(event as NavigateScreen);
    }
  }

  void _buildHandleMessage(DisplayMessage displayMessage) {
    final message = displayMessage.message;
    final type = displayMessage.type;
    switch (type) {
      case DisplayMessageType.toast:
        context.showToast(AppToast(message: message ?? ''));
      default:
        break;
    }
  }

  void _buildHandleActionEvent(NavigateScreen screen) {
    switch (screen.target) {
      case AppRoutes.uploadECG:
        final data = screen.data as Uint8List;
        navigatorKey.currentContext?.push(
            settings: RouteSettings(name: screen.target),
            builder: (context) =>
                SaveEcgScreen(ecgImage: data, patientData: widget.patientData));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ECGCaptureBloc>(
        create: (_) => bloc,
        child: BlocBuilder<ECGCaptureBloc, ECGCaptureData>(
            builder: (_, __) => Scaffold(
                backgroundColor: AppColors.backgroundColor,
                appBar: AppBar(
                    title:
                        Text(AppLocalization.currentLocalization().captureECG)),
                body: _MainContent(bloc: bloc))));
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final ECGCaptureBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const Center(child: AppLoader());
      case ScreenState.content:
        return _ECGCaptureContent(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage!, onRetryTap: () {});
    }
  }
}

class _ECGCaptureContent extends StatelessWidget {
  final ECGCaptureBloc bloc;

  const _ECGCaptureContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DeviceConnectionContent(bloc: bloc),
        const Gap(Dimens.navigationBarPaddingMedium),
        Expanded(
          child: Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: Dimens.spaceMedium,
                  horizontal: Dimens.space3xSmall),
              child: _WebPlotting(bloc: bloc)),
        ),
      ],
    );
  }
}

class _DeviceConnectionContent extends StatelessWidget {
  final ECGCaptureBloc bloc;
  const _DeviceConnectionContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimens.spaceXMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Visibility(
                visible: !bloc.state.isEcgGenerating,
                child: ElevatedButton(
                    onPressed: () => bloc.state.isConnecting
                        ? null
                        : (bloc.state.isConnected
                            ? bloc.add(DisconnectPort())
                            : bloc.add(ConnectToPort())),
                    child: Text(bloc.state.isConnecting
                        ? AppLocalization.currentLocalization().connecting
                        : (bloc.state.isConnected
                            ? AppLocalization.currentLocalization()
                                .disconnectDevice
                            : AppLocalization.currentLocalization()
                                .connectDevice))),
              ),

              const Gap(Dimens.spaceSmall),
              Visibility(
                visible: bloc.state.isConnected || !bloc.state.isEcgGenerating,
                child: ElevatedButton(
                  onPressed: () => bloc.add(GenerateEcgEvent()),
                  child:
                      Text(AppLocalization.currentLocalization().generateEcg),
                ),
              ),
            ],
          ),
          const Gap(Dimens.space3xMedium),
          Text(
            'Status: ${bloc.state.isConnected ? AppLocalization.currentLocalization().connected : AppLocalization.currentLocalization().disconnected}',
            style: TextStyle(
              fontSize: Dimens.fontSizeSixteen,
              fontWeight: FontWeight.bold,
              color: bloc.state.isConnected ? AppColors.green : AppColors.red,
            ),
          ),
        ],
      ),
    );
  }
}

class _WebPlotting extends StatelessWidget {
  const _WebPlotting({required this.bloc});

  final ECGCaptureBloc bloc;

  @override
  Widget build(BuildContext context) {
    return InAppWebView(
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
          clearCache: true,
          supportZoom: true,
          disableHorizontalScroll: false,
          disableVerticalScroll: false,
          transparentBackground: false,
          allowsInlineMediaPlayback: true,
          mediaPlaybackRequiresUserGesture: false,
          initialScale: 100,
          useWideViewPort: true,
          loadWithOverviewMode: false,
          builtInZoomControls: false,
          displayZoomControls: false,
          verticalScrollBarEnabled: true,
          horizontalScrollBarEnabled: true,
        ),
        onWebViewCreated: (InAppWebViewController webViewController) =>
            bloc.add(SetWebViewControllerEvent(webViewController)));
  }
}
