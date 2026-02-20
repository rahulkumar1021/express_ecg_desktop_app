import  'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../bloc/ecg_capture/ecg_capture_bloc.dart';
import '../../bloc/ecg_capture/ecg_capture_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/colors.dart';
import '../../core/utils/dimens.dart';
import '../../core/utils/images.dart';
import '../../core/utils/routes.dart';
import '../../core/utils/styles.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/model/patient_data_hive.dart';
import '../common/app_loader.dart';
import '../common/app_text_field.dart';
import '../common/app_toast.dart';
import '../common/buttons/elevated_button.dart';
import '../common/confirmation_alert_dialog.dart';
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
      case const (CloseScreen):
        navigatorKey.currentContext!.pop(true);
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

  void _buildHandleActionEvent(NavigateScreen screen) async {
    switch (screen.target) {
      case AppRoutes.generatingECGBottomSheet:
        navigatorKey.currentContext!.showBottomSheet(
            borderRadius: Dimens.fontSizeSixteen,
            child: const SafeArea(child: _GeneratingECGBottomSheet()),
            backgroundColor: AppColors.shapeDecorationContainerColor,
            isDismissible: false);
      case AppRoutes.backDialog:
        _presentExitConfirmationDialog();
      case AppRoutes.uploadECG:
        final data = screen.data as Map;
        final imageData = data['image'];
        final rawData = data['rawEcg'];
        final deviceID = data['deviceId'];
        final result = await navigatorKey.currentContext?.push(
            settings: RouteSettings(name: screen.target),
            builder: (context) => SaveEcgScreen(
                ecgImage: imageData,
                patientData: widget.patientData,
                rawEcg: rawData,
                deviceID: deviceID));
        bloc.add(ResetScreenEvent());
        if (result != null && result == true) {
          bloc.add(RetryEvent());
          bloc.add(CloseScreenEvent());
        }
    }
  }

  void _presentExitConfirmationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => ConfirmationAlertDialog(
          message: AppLocalization.currentLocalization().backConformation,
          positiveButtonTitle: AppLocalization.currentLocalization().yes,
          negativeButtonTitle: AppLocalization.currentLocalization().no,
          onPositiveTap: () => bloc.add(BackTapYesEvent())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocProvider<ECGCaptureBloc>(
          create: (_) => bloc,
          child: BlocBuilder<ECGCaptureBloc, ECGCaptureData>(
              builder: (_, __) => Scaffold(
                  backgroundColor: AppColors.backgroundColor,
                  appBar: AppBar(
                      title: Text(
                          AppLocalization.currentLocalization().captureECG)),
                  body: _MainContent(bloc: bloc)))),
    );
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
    return WillPopScope(
        onWillPop: () async {
          bloc.add(BackButtonPressedEvent());
          return false;
        },
        child: Platform.isWindows
            ? Column(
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
        )
            : _AndroidPlottingView(bloc: bloc));
  }
}

class _AndroidPlottingView extends StatelessWidget {
  final ECGCaptureBloc bloc;

  const _AndroidPlottingView({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DeviceIdSection(bloc: bloc),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
                vertical: Dimens.spaceMedium, horizontal: Dimens.space2xSmall),
            child: IndexedStack(
                index: bloc.state.isEcgGenerating ? 0 : 1,
                children: [const SizedBox(), _AndroidWebPlotting(bloc: bloc)]),
          ),
        ),
        _BottomButtonView(bloc: bloc),
        const Gap(Dimens.spaceMedium),
      ],
    );
  }
}

class _DeviceIdSection extends StatefulWidget {
  final ECGCaptureBloc bloc;

  const _DeviceIdSection({required this.bloc});

  @override
  State<_DeviceIdSection> createState() => _DeviceIdSectionState();
}

class _DeviceIdSectionState extends State<_DeviceIdSection> {
  late final TextEditingController _controller;
  String? _lastSyncedDeviceId;

  @override
  void initState() {
    super.initState();
    final initialId = widget.bloc.state.deviceId ?? '';
    _controller = TextEditingController(text: initialId);
    _lastSyncedDeviceId = initialId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Syncs the TextEditingController with the bloc state deviceId.
  /// This handles the case where the bloc loads the deviceId asynchronously
  /// from Hive after the controller has already been initialized.
  void _syncControllerIfNeeded(String? deviceId) {
    final incoming = deviceId ?? '';

    // Only sync if:
    // 1. The incoming ID is non-empty (Hive has returned a value)
    // 2. It differs from the last synced value (avoid redundant updates)
    // 3. The user hasn't already typed something themselves
    if (incoming.isNotEmpty &&
        incoming != _lastSyncedDeviceId &&
        _controller.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.text = incoming;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: incoming.length),
        );
        _lastSyncedDeviceId = incoming;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sync on every rebuild triggered by BlocBuilder above
    _syncControllerIfNeeded(widget.bloc.state.deviceId);

    final bool hasError = widget.bloc.state.showDeviceIdError;
    final bool isGenerating =
        widget.bloc.state.isEcgGenerating || widget.bloc.state.isConnected;

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: Dimens.spaceXMedium, vertical: Dimens.spaceSmall),
      child: AppTextField(
        onTapOutside: () => navigatorKey.currentContext?.hideKeyboard(),
        textEditingController: _controller,
        enabled: !isGenerating,
        maxLength: 20,
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\-_]')),
          LengthLimitingTextInputFormatter(20),
        ],
        labelText: 'Device ID',
        errorText: hasError ? 'Please enter your ecg device id' : null,
        textChanged: (value) =>
            widget.bloc.add(DeviceIdChangedEvent(deviceId: value)),
      ),
    );
  }
}

class _DeviceConnectionContent extends StatelessWidget {
  final ECGCaptureBloc bloc;

  const _DeviceConnectionContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimens.spaceXMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 1,
                child: Visibility(
                    visible: !bloc.state.isConnected,
                    child: AppElevatedButton(
                        onTap: () => bloc.state.isConnecting
                            ? null
                            : bloc.add(ConnectToPort()),
                        title: bloc.state.isConnecting
                            ? AppLocalization.currentLocalization().connecting
                            : AppLocalization.currentLocalization()
                            .connectDevice)),
              ),
              const Spacer(),
              Expanded(flex: 2, child: _DeviceIdSection(bloc: bloc)),
              const Spacer(),
              Expanded(
                child: Visibility(
                  visible:
                  bloc.state.isConnected && !bloc.state.isEcgGenerating,
                  child: AppElevatedButton(
                    onTap: () => bloc.add(GenerateEcgEvent()),
                    title: AppLocalization.currentLocalization().generateEcg,
                  ),
                ),
              ),
            ],
          ),
          const Gap(Dimens.space3xMedium),
          Center(
            child: Text(
              'Status: ${bloc.state.isEcgGenerating ? AppLocalization.currentLocalization().generatingECG : bloc.state.isConnected ? AppLocalization.currentLocalization().connected : AppLocalization.currentLocalization().disconnected}',
              style: TextStyle(
                fontSize: Dimens.fontSizeEighteen,
                fontWeight: FontWeight.bold,
                color: bloc.state.isConnected ? AppColors.green : AppColors.red,
              ),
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

class _BottomButtonView extends StatelessWidget {
  final ECGCaptureBloc bloc;

  const _BottomButtonView({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return (bloc.state.isDeviceConnected
        ? _GeneratingECGORStartStopButtons(bloc: bloc)
        : const _ConnectDeviceButton());
  }
}

class _GeneratingECGORStartStopButtons extends StatelessWidget {
  final ECGCaptureBloc bloc;

  const _GeneratingECGORStartStopButtons({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        const Gap(Dimens.spaceMedium),
        Expanded(child: _StartStopDeviceButton(bloc: bloc)),
        const Gap(Dimens.spaceMedium),
        Expanded(child: _GenerateECGButton(bloc: bloc)),
        const Gap(Dimens.spaceMedium),
      ],
    );
  }
}

class _GenerateECGButton extends StatelessWidget {
  const _GenerateECGButton({required this.bloc});

  final ECGCaptureBloc bloc;

  @override
  Widget build(BuildContext context) {
    return _GradientButton(
        onTap: () => bloc.state.isDeviceDataStreaming
            ? bloc.add(AndroidGenerateECGEvent())
            : null,
        title: AppLocalization.currentLocalization().generateEcg);
  }
}

class _StartStopDeviceButton extends StatelessWidget {
  const _StartStopDeviceButton({required this.bloc});

  final ECGCaptureBloc bloc;

  @override
  Widget build(BuildContext context) {
    return _GradientButton(
      title: bloc.state.isDeviceDataStreaming
          ? AppLocalization.currentLocalization().stopDevice
          : AppLocalization.currentLocalization().startDevice,
      onTap: () => bloc.add(StartStopDeviceEvent()),
    );
  }
}

class _ConnectDeviceButton extends StatelessWidget {
  const _ConnectDeviceButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimens.spaceMedium),
      child: _GradientButton(
        title: AppLocalization.currentLocalization().pleaseConnectUsbDevice,
        onTap: null,
      ),
    );
  }
}

class _GeneratingECGBottomSheet extends StatelessWidget {
  const _GeneratingECGBottomSheet();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
            vertical: Dimens.fontSizeTen, horizontal: Dimens.spaceLarge),
        decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Dimens.radius2xSmall),
                topRight: Radius.circular(Dimens.radius2xSmall))),
        child: SingleChildScrollView(
          child: Wrap(
            direction: Axis.vertical,
            runAlignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Dimens.spaceMin),
                child: SvgPicture.asset(Images.generatingECG,
                    height: Dimens.iconXLarge, width: Dimens.iconXLarge),
              ),
              Text(
                  AppLocalization.currentLocalization()
                      .uploadingECGBottomSheetText,
                  style: AppFontTextStyles.textStyleBold(),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String title;
  final Function()? onTap;

  const _GradientButton({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppElevatedButton(
      title: title,
      titleTextStyle: AppFontTextStyles.buttonTextStyle()
          .copyWith(fontSize: Dimens.fontSizeSixteen, color: AppColors.white),
      onTap: onTap,
    );
  }
}

class _AndroidWebPlotting extends StatefulWidget {
  const _AndroidWebPlotting({required this.bloc});

  final ECGCaptureBloc bloc;

  @override
  State<_AndroidWebPlotting> createState() => __AndroidWebPlottingState();
}

class __AndroidWebPlottingState extends State<_AndroidWebPlotting> {
  late WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = webViewController;
    widget.bloc.add(SetAndroidWebViewControllerEvent(controller));
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(
      controller: controller,
    );
  }

  WebViewController get webViewController => WebViewController();
}