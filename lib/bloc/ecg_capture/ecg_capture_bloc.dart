import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';

import '../../core/constants.dart';
import '../../core/utils/htmls.dart';
import '../../pigeon/ecg_device_api.dart';
import 'ecg_capture_contract.dart';

class ECGCaptureBloc extends BaseBloc<ECGCaptureEvent, ECGCaptureData> {
  ECGCaptureBloc() : super(initState) {
    on<InitECGCaptureEvent>(_initECGCaptureEvent);
    on<SetWebViewControllerEvent>(_setWebViewControllerEvent);
    on<SetupWebViewControllerEvent>(_setupWebViewControllerEvent);
    on<UpdateECGCaptureState>((event, emit) => emit(event.state));
    on<ConnectToPort>(_connectToPort);
    on<GenerateEcgEvent>(_generateECGEvent);
    on<DisconnectPort>(_disconnectPort);
  }

  StreamSubscription<Uint8List>? _captureData;
  StreamSubscription<Uint8List>? _generateData;
  final EcgDeviceApi _ecgDeviceApi = EcgDeviceApi();
  final List<String> _availablePorts = [];
  final List<String> _generatedDataList = [];
  SerialPort? _port;
  InAppWebViewController? _webViewController;

  static ECGCaptureData get initState => (ECGCaptureDataBuilder()
        ..state = ScreenState.content
        ..isConnected = false
        ..isConnecting = false
        ..isEcgGenerating = false
        ..errorMessage = '')
      .build();

  void _initECGCaptureEvent(InitECGCaptureEvent event, __) async {
    if (!kIsWeb && InAppWebViewPlatform.instance == null) {
      try {
        await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
      } catch (e) {
        if (kDebugMode) {
          printLog(message: 'WebView initialization error: $e');
        }
      }
    }
  }

  void _setWebViewControllerEvent(SetWebViewControllerEvent event, __) {
    _webViewController = event.webViewController;
    add(SetupWebViewControllerEvent());
  }

  void _setupWebViewControllerEvent(_, __) async {
    if (_webViewController is InAppWebViewController) {
      add(UpdateECGCaptureState(
          state.rebuild((updates) => updates..state = ScreenState.loading)));
      if (state.isEcgGenerating) {
        add(ConnectToPort());
        _webViewController?.addJavaScriptHandler(
            handlerName: AppConstants.ecgGeneratedGraph, callback: (_) {});
        await _webViewController
            ?.loadFile(assetFilePath: Htmls.generatingECGHtml)
            .whenComplete(() => add(UpdateECGCaptureState(state
                .rebuild((updates) => updates..state = ScreenState.content))));
      } else {
        _webViewController?.addJavaScriptHandler(
            handlerName: AppConstants.ecgCapturededGraph, callback: (_) {});
        await _webViewController
            ?.loadFile(assetFilePath: Htmls.capturtingECGHtml)
            .whenComplete(() => add(UpdateECGCaptureState(state
                .rebuild((updates) => updates..state = ScreenState.content))));
      }
    }
  }

  void _generateECGEvent(_, __) {
    _generatedDataList.clear();
    add(UpdateECGCaptureState(state.rebuild((updates) => updates
      ..state = ScreenState.loading
      ..isEcgGenerating = true)));
    add(DisconnectPort());
    add(SetupWebViewControllerEvent());
  }

  Future<void> _connectToPort(_, __) async {
    add(UpdateECGCaptureState(state.rebuild((u) => u..isConnecting = true)));

    var ports = SerialPort.availablePorts;
    _availablePorts.addAll(ports);

    try {
      if (_availablePorts.isEmpty) {
        add(UpdateECGCaptureState(
            state.rebuild((u) => u..isConnecting = false)));
        return;
      }

      _port = _availablePorts
          .map((portName) => SerialPort(portName))
          .firstWhere(
              (serialPort) => serialPort.vendorId == AppConstants.ecgVendorID,
              orElse: () => throw Exception('ECG Device not found'));

      if (_port!.openReadWrite()) {
        _port!.config.baudRate = 500000;
        _port!.config.bits = 8;
        _port!.config.stopBits = 1;
        _port!.config.parity = 0;

        add(UpdateECGCaptureState(state.rebuild((u) => u
          ..isConnected = true
          ..isConnecting = false)));

        _startListeningForData(_port);
      } else {
        add(UpdateECGCaptureState(
            state.rebuild((u) => u..isConnecting = false)));
      }
    } catch (e) {
      add(UpdateECGCaptureState(state.rebuild((u) => u
        ..isConnected = false
        ..isConnecting = false)));
    }
  }

  void _startListeningForData([SerialPort? port]) {
    if (_port == null) {
      return;
    }

    _captureData?.cancel();
    _generateData?.cancel();

    final reader = SerialPortReader(_port!);

    if (state.isEcgGenerating) {
      _generateData = reader.stream.listen((data) async {
        try {
          await _ecgDeviceApi
              .filterDataWithScaling(String.fromCharCodes(data))
              .then((data) => _generatedDataList.add('"$data"'));

          // Continue sending data to JavaScript until we have 5000 samples
          if (_generatedDataList.length == 5000) {
            for (var data in _generatedDataList) {
              _plotGeneratedData('[$data]');
            }
          }

          // When we reach 5000 samples, stop sending individual data
          if (_generatedDataList.length > 5000) {
            printLog(
                message:
                    'Collected 5000 ECG samples, stopping data transmission');
            add(DisconnectPort());
          }
        } catch (e) {
          printLog(message: e);
        }
      },
          onError: (error) => add(DisconnectPort()),
          onDone: () => add(DisconnectPort()));
    } else {
      _captureData = reader.stream.listen((data) async {
        try {
          await _ecgDeviceApi
              .filterDataWithScaling(String.fromCharCodes(data))
              .then((data) => _sendDataToJavaScript(data));
        } catch (e) {
          printLog(message: e);
        }
      },
          onError: (error) => add(DisconnectPort()),
          onDone: () => add(DisconnectPort()));
    }

    printLog(message: 'Started listening for ECG data');
  }

  void _plotGeneratedData(String processedData) {
    if (_webViewController == null) {
      printLog(message: 'WebViewController is null, skipping');
      return;
    }

    try {
      final js = '''
        try {
          if (typeof generateEcgImage === 'function') {
            generateEcgImage('$processedData');
          } else {
            console.error('generateEcgImage not found');
          }
        } catch (e) {
          console.error('JS Error:', e);
        }
      ''';

      _webViewController?.evaluateJavascript(source: js);
    } catch (e) {
      printLog(message: 'Error sending JS: $e');
    }
  }

  void _sendDataToJavaScript(String processedData) {
    if (_webViewController == null) {
      printLog(message: 'WebViewController is null, skipping');
      return;
    }

    try {
      final values = processedData.split(',').map((e) {
        try {
          return double.parse(e.trim()).toStringAsFixed(2);
        } catch (_) {
          return '0.00';
        }
      }).toList();

      final payload = '[${values.take(12).join(',')}]';
      final js = '''
        try {
          if (typeof AndroidDatahospi === 'function') {
            AndroidDatahospi('$payload');
          } else {
            console.error('AndroidDatahospi not found');
          }
        } catch (e) {
          console.error('JS Error:', e);
        }
      ''';

      _webViewController?.evaluateJavascript(source: js);
    } catch (e) {
      printLog(message: 'Error sending JS: $e');
    }
  }

  void _disconnectPort(_, __) {
    _captureData?.cancel();
    _generateData?.cancel();
    _captureData = null;
    _generateData = null;
    _generatedDataList.clear();
    _port?.close();
    _port = null;

    add(UpdateECGCaptureState(state.rebuild((u) => u..isConnected = false)));
  }

  @override
  Future<void> close() {
    _webViewController?.dispose();
    _captureData?.cancel();
    _generateData?.cancel();
    _port?.close();
    _generatedDataList.clear();
    return super.close();
  }
}
