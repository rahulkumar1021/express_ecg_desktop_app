import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
part 'ecg_capture_contract.g.dart';

abstract class ECGCaptureData implements Built<ECGCaptureData, ECGCaptureDataBuilder> {
  factory ECGCaptureData([void Function(ECGCaptureDataBuilder) updates]) = _$ECGCaptureData;

  ECGCaptureData._();

  ScreenState get state;

  bool get isConnected;

  bool get isConnecting;

  String? get errorMessage;

  bool get isEcgGenerating;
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
