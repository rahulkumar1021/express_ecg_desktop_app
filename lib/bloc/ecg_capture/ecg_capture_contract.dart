import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../api/measurement_model.dart';

part 'ecg_capture_contract.g.dart';

abstract class ECGCaptureData
    implements Built<ECGCaptureData, ECGCaptureDataBuilder> {
  factory ECGCaptureData([void Function(ECGCaptureDataBuilder) updates]) =
  _$ECGCaptureData;

  ECGCaptureData._();

  ScreenState get state;

  bool get isConnected;

  bool get isConnecting;

  String? get errorMessage;

  bool get isEcgGenerating;

  WebViewController? get webViewController;

  List<MeasurementsModel>? get measurementsModel;

  String? get rawEcgData;

  String? get ecgImage;

  bool get isDeviceConnected;

  bool get isDeviceDataStreaming;

  String? get deviceId;

  bool get showDeviceIdError;
}

abstract class ECGCaptureEvent {}

class InitECGCaptureEvent extends ECGCaptureEvent {}

class SetWebViewControllerEvent extends ECGCaptureEvent {
  final InAppWebViewController? webViewController;

  SetWebViewControllerEvent(this.webViewController);
}

class SetupWebViewControllerEvent extends ECGCaptureEvent {}

class UpdateECGCaptureState extends ECGCaptureEvent {
  final ECGCaptureData state;

  UpdateECGCaptureState(this.state);
}

class ConnectToPort extends ECGCaptureEvent {}

class DisconnectPort extends ECGCaptureEvent {}

class RetryEvent extends ECGCaptureEvent {}

class OnConnectionStatusChanged extends ECGCaptureEvent {
  final bool isConnected;

  OnConnectionStatusChanged(this.isConnected);
}

class OnDataReceived extends ECGCaptureEvent {
  final String data;

  OnDataReceived(this.data);
}

class GenerateEcgEvent extends ECGCaptureEvent {}

class SetAndroidWebViewControllerEvent extends ECGCaptureEvent {
  final WebViewController webViewController;

  SetAndroidWebViewControllerEvent(this.webViewController);
}

class SetupAndroidWebViewControllerEvent extends ECGCaptureEvent {}

class DeviceConnectedChangeEvent extends ECGCaptureEvent {
  final bool status;

  DeviceConnectedChangeEvent({required this.status});
}

class DeviceDataStreamingStatusEvent extends ECGCaptureEvent {
  final bool status;

  DeviceDataStreamingStatusEvent({required this.status});
}

class BackButtonPressedEvent extends ECGCaptureEvent {}

class CloseScreenEvent extends ECGCaptureEvent {}

class BackTapYesEvent extends ECGCaptureEvent {}

class StartStopDeviceEvent extends ECGCaptureEvent {}

class CheckDeviceConnectionStatusEvent extends ECGCaptureEvent {}

class AndroidGenerateECGEvent extends ECGCaptureEvent {}

class NavigateUploadScreen extends ECGCaptureEvent {}

class SetRawDataEvent extends ECGCaptureEvent {
  final String rawData;

  SetRawDataEvent({required this.rawData});
}

class ResetScreenEvent extends ECGCaptureEvent {}

class DeviceIdChangedEvent extends ECGCaptureEvent {
  final String deviceId;

  DeviceIdChangedEvent({required this.deviceId});
}