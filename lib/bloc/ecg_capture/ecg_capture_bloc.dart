import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../core/constants.dart';
import '../../core/utils/htmls.dart';
import '../../service/ecg_device/ecg_device_service.dart';
import 'ecg_capture_contract.dart';

class ECGCaptureBloc extends BaseBloc<ECGCaptureEvent, ECGCaptureData> {
  ECGCaptureBloc(this._ecgDeviceService) : super(initState) {
    on<InitECGCaptureEvent>(_initECGCaptureEvent);
    on<SetWebViewControllerEvent>(_setWebViewControllerEvent);
    on<SetupWebViewControllerEvent>(_setupWebViewControllerEvent);
    on<UpdateECGCaptureState>((event, emit) => emit(event.state));
    on<ConnectToPort>(_connectToPort);
    on<GenerateEcgEvent>(_generateECGEvent);
    on<DisconnectPort>(_disconnectPort);

    _initializeService();
    _setupStreamListeners();
  }

  final EcgDeviceService _ecgDeviceService;
  final List<String> _generatedDataList = [];
  InAppWebViewController? _webViewController;

  // Stream subscriptions
  late StreamSubscription<bool> _connectionStatusSubscription;
  late StreamSubscription<String> _dataSubscription;
  late StreamSubscription<List<String>> _plottingDataSubscription;

  bool _shouldProcessData = false;

  static ECGCaptureData get initState => (ECGCaptureDataBuilder()
        ..state = ScreenState.content
        ..isConnected = false
        ..isConnecting = false
        ..isEcgGenerating = false
        ..errorMessage = '')
      .build();

  Future<void> _initializeService() async {
    await _ecgDeviceService.initialize();
  }

  void _setupStreamListeners() {
    // Connection status stream
    _connectionStatusSubscription =
        _ecgDeviceService.connectionStatusStream.listen(
      (isConnected) {
        if (state.isConnected != isConnected) {
          _shouldProcessData = isConnected;

          add(UpdateECGCaptureState(
              state.rebuild((u) => u..isConnected = isConnected)));

          if (!isConnected) {
            _cleanupOnDisconnection();
          }
        }
      },
      onError: (error) {
        printLog(message: 'Connection status stream error: $error');
      },
    );

    // Data stream
    _dataSubscription = _ecgDeviceService.dataStream.listen(
      (data) => _handleDataReceived(data),
      onError: (error) {
        printLog(message: 'Data stream error: $error');
      },
    );

    // Plotting data stream
    _plottingDataSubscription = _ecgDeviceService.plottingDataStream.listen(
      (batch) => _handlePlottingDataReceived(batch),
      onError: (error) {
        printLog(message: 'Plotting data stream error: $error');
      },
    );
  }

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
    _shouldProcessData = false;

    add(UpdateECGCaptureState(state.rebuild((updates) => updates
      ..state = ScreenState.loading
      ..isEcgGenerating = true)));
    add(DisconnectPort());
    add(SetupWebViewControllerEvent());
  }

  Future<void> _connectToPort(_, __) async {
    add(UpdateECGCaptureState(state.rebuild((u) => u..isConnecting = true)));

    try {
      final connected = await _ecgDeviceService.connectToDevice();

      add(UpdateECGCaptureState(state.rebuild((u) => u
        ..isConnected = connected
        ..isConnecting = false)));

      if (connected) {
        _shouldProcessData = true;
        printLog(message: 'Connected via ECG Device Service');
      } else {
        _shouldProcessData = false;
        printLog(message: 'Failed to connect via ECG Device Service');
      }
    } catch (e) {
      printLog(message: 'ECG Device Service connection error: $e');
      _shouldProcessData = false;
      add(UpdateECGCaptureState(state.rebuild((u) => u
        ..isConnected = false
        ..isConnecting = false)));
    }
  }

  void _disconnectPort(_, __) async {
    _shouldProcessData = false;

    try {
      await _ecgDeviceService.disconnectFromDevice();
      printLog(message: 'Disconnected via ECG Device Service');
    } catch (e) {
      printLog(message: 'ECG Device Service disconnection error: $e');
    }

    _cleanupOnDisconnection();
  }

  void _cleanupOnDisconnection() {
    _shouldProcessData = false;
    _generatedDataList.clear();
  }

  // Data handling methods
  void _handleDataReceived(String data) {
    if (!_shouldProcessData || _webViewController == null || data.isEmpty) {
      return;
    }

    try {
      if (state.isEcgGenerating) {
        // Handle ECG generation mode
      } else {
        _sendBatchDataToJavaScript(data);
      }
    } catch (e) {
      printLog(message: 'Error in _handleDataReceived: $e');
    }
  }

  void _handlePlottingDataReceived(List<String> batch) {
    printLog(
        message: 'Received plotting data batch with ${batch.length} items');
    // Handle plotting data if needed
  }

  void _sendBatchDataToJavaScript(String jsonArrayString) {
    if (_webViewController == null || !_shouldProcessData) {
      return;
    }

    try {
      final js = '''
        try {
          if (typeof AndroidData === 'function') {
            AndroidData('$jsonArrayString');
          } else {
            console.error('AndroidData function not found');
          }
        } catch (e) {
          console.error('JS Error in AndroidData:', e);
          console.log('Data received:', '$jsonArrayString');
        }
      ''';

      _webViewController!.evaluateJavascript(source: js);
    } catch (e) {
      printLog(message: 'Error sending JSON batch: $e');
    }
  }

  @override
  Future<void> close() {
    _shouldProcessData = false;

    // Cancel subscriptions
    _connectionStatusSubscription.cancel();
    _dataSubscription.cancel();
    _plottingDataSubscription.cancel();

    _cleanupOnDisconnection();
    return super.close();
  }
}
