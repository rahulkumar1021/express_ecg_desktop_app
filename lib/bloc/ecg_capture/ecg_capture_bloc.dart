import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../api/measurement_model.dart';
import '../../core/constants.dart';
import '../../core/utils/htmls.dart';
import '../../core/utils/images.dart';
import '../../core/utils/regexp.dart';
import '../../core/utils/routes.dart';
import '../../localization/app_localization.dart';
import '../../pigeon/ecg_android_device_api.g.dart';
import '../../service/ecg_device/ecg_android_device_service.dart';
import '../../service/ecg_device/ecg_device_service.dart';
import '../../service/ecg_image/ecg_image_service.dart';
import '../../service/hive/hive_service.dart';
import 'ecg_capture_contract.dart';

class ECGCaptureBloc extends BaseBloc<ECGCaptureEvent, ECGCaptureData> {
  ECGCaptureBloc(this._ecgDeviceService, this._graphHelperService,
      this._ecgAndroidDeviceService, this._hiveService)
      : super(initState) {
    on<InitECGCaptureEvent>(_initECGCaptureEvent);
    on<SetWebViewControllerEvent>(_setWebViewControllerEvent);
    on<SetupWebViewControllerEvent>(_setupWebViewControllerEvent);
    on<RetryEvent>(_retryEvent);
    on<UpdateECGCaptureState>((event, emit) => emit(event.state));
    on<ConnectToPort>(_connectToPort);
    on<GenerateEcgEvent>(_generateECGEvent);
    on<DisconnectPort>(_disconnectPort);
    on<DeviceConnectedChangeEvent>(_deviceConnectedChangeEvent);
    on<SetAndroidWebViewControllerEvent>(_setAndroidWebViewControllerEvent);
    on<SetupAndroidWebViewControllerEvent>(_setupAndroidWebViewControllerEvent);
    on<DeviceDataStreamingStatusEvent>(_deviceDataStreamingStatusEvent);
    on<CloseScreenEvent>(_closeScreenEvent);
    on<StartStopDeviceEvent>(_startStopDeviceEvent);
    on<BackButtonPressedEvent>(_backButtonPressedEvent);
    on<BackTapYesEvent>(_backTapYesEvent);
    on<AndroidGenerateECGEvent>(_androidGenerateECGEvent);
    on<SetRawDataEvent>(_setRawDataEvent);
    on<ResetScreenEvent>(_resetScreenEvent);
    on<CheckDeviceConnectionStatusEvent>(_checkDeviceConnectionStatusEvent);
    on<DeviceIdChangedEvent>(_deviceIdChangedEvent);
    _initializeService();
    _setupStreamListeners();
    _setUpListener();
  }

  final EcgDeviceService _ecgDeviceService;
  final EcgAndroidDeviceService _ecgAndroidDeviceService;
  final GraphHelperService _graphHelperService;
  final HiveService _hiveService;
  InAppWebViewController? _webViewController;
  final List<String> _generatedSampleBuffer = [];
  final int _maxGeneratedSamples = 5000;
  late StreamSubscription<bool> _connectionStatusSubscription;
  late StreamSubscription<String> _dataSubscription;

  bool _shouldProcessData = false;

  static ECGCaptureData get initState =>
      (ECGCaptureDataBuilder()
        ..state = ScreenState.content
        ..isConnected = false
        ..isConnecting = false
        ..isEcgGenerating = false
        ..isDeviceConnected = false
        ..isDeviceDataStreaming = false
        ..isEcgGenerating = false
        ..ecgImage = ''
        ..deviceId = ''
        ..showDeviceIdError = false
        ..errorMessage = '')
          .build();

  Future<void> _initializeService() async =>
      await _ecgDeviceService.initialize();

  void _setupStreamListeners() {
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

    _dataSubscription = _ecgDeviceService.dataStream.listen(
          (data) => _handleDataReceived(data),
      onError: (error) {
        printLog(message: 'Data stream error: $error');
      },
    );
  }

  void _initECGCaptureEvent(InitECGCaptureEvent event, __) async {
    final lastDeviceId = _hiveService.getLastUsedDeviceId() ?? '';
    add(UpdateECGCaptureState(
        state.rebuild((u) => u..deviceId = lastDeviceId)));

    if (Platform.isWindows) {
      if (!kIsWeb && InAppWebViewPlatform.instance == null) {
        try {
          await InAppWebViewController.setWebContentsDebuggingEnabled(
              kDebugMode);
        } catch (e) {
          if (kDebugMode) {
            printLog(message: 'WebView initialization error: $e');
          }
        }
      }
    } else {
      _ecgAndroidDeviceService.setCallBack(DeviceCommunicationType.usb);
      add(UpdateECGCaptureState(
          state.rebuild((u) => u..state = ScreenState.content)));
      add(CheckDeviceConnectionStatusEvent());
    }
  }

  void _retryEvent(_, __) {
    add(UpdateECGCaptureState(state.rebuild((u) =>
    u
      ..state = ScreenState.content
      ..isConnected = false
      ..isConnecting = false
      ..isEcgGenerating = false)));
    add(SetWebViewControllerEvent(_webViewController));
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
        _webViewController?.addJavaScriptHandler(
            handlerName: AppConstants.ecgGeneratedGraph,
            callback: (args) => _onEcgImageReceived(args));
        await _webViewController
            ?.loadFile(assetFilePath: Htmls.generatingECGHtml)
            .whenComplete(() =>
            add(UpdateECGCaptureState(state
                .rebuild((updates) => updates..state = ScreenState.content))));
      } else {
        _webViewController?.addJavaScriptHandler(
            handlerName: AppConstants.ecgCapturededGraph, callback: (_) {});
        await _webViewController
            ?.loadFile(assetFilePath: Htmls.capturtingECGHtml)
            .whenComplete(() =>
            add(UpdateECGCaptureState(state
                .rebuild((updates) => updates..state = ScreenState.content))));
      }
    }
  }

  void _onEcgImageReceived(List<dynamic> args) async {
    if (args.isEmpty) return;

    final base64Message = args[0];

    final imageWithGraph =
    await _graphHelperService.base64ToImage(base64Message);
    Uint8List ecgImageBytes = _convertBase64Image(imageWithGraph);

    add(UpdateECGCaptureState(
      state.rebuild((u) => u..isEcgGenerating = false),
    ));
    add(DisconnectPort());
    dispatchViewEvent(NavigateScreen(
      AppRoutes.uploadECG,
      data: {
        'image': ecgImageBytes,
        'rawEcg': _generatedSampleBuffer,
        'deviceId': state.deviceId ?? '',
      },
    ));
  }

  Uint8List _convertBase64Image(String base64String) =>
      base64.decode(base64String.replaceAll(RegExps.ecgImageConvert, ''));

  void _send5000SamplesToJS() {
    if (_webViewController == null) return;

    try {
      final jsonData = json.encode(_generatedSampleBuffer);

      final js = '''
      try {
        if (typeof generateEcgImage === 'function') {
          generateEcgImage('$jsonData');
        }
      } catch (e) {
        console.error('ECG JS Error', e);
      }
    ''';

      _webViewController!.evaluateJavascript(source: js);
    } catch (e) {
      printLog(message: 'Error sending 5000 samples to JS: $e');
    }
  }

  void _generateECGEvent(_, __) async {
    _generatedSampleBuffer.clear();

    add(UpdateECGCaptureState(state.rebuild((updates) =>
    updates
      ..state = ScreenState.loading
      ..isEcgGenerating = true)));

    try {
      await _ecgDeviceService.startEcgGeneration();
    } catch (e) {
      printLog(message: 'Error starting ECG generation: $e');
    }

    add(SetupWebViewControllerEvent());
  }

  Future<void> _connectToPort(_, __) async {
    // Guard: device ID must be filled before connecting
    if (state.deviceId == null || state.deviceId!.trim().isEmpty) {
      add(UpdateECGCaptureState(
          state.rebuild((u) => u..showDeviceIdError = true)));
      return;
    }

    add(UpdateECGCaptureState(state.rebuild((u) => u..isConnecting = true)));

    try {
      final connected = await _ecgDeviceService.connectToDevice();

      add(UpdateECGCaptureState(state.rebuild((u) =>
      u
        ..isConnected = connected
        ..isConnecting = false)));

      if (connected) {
        _shouldProcessData = true;
        printLog(message: 'Connected via ECG Device Service');
      } else {
        _shouldProcessData = false;
        dispatchViewEvent(DisplayMessage(
            message: AppLocalization
                .currentLocalization()
                .pleaseConnectDevice,
            type: DisplayMessageType.toast));
      }
    } catch (e) {
      printLog(message: 'ECG Device Service connection error: $e');
      _shouldProcessData = false;
      add(UpdateECGCaptureState(state.rebuild((u) =>
      u
        ..isConnected = false
        ..isConnecting = false)));
    }
  }

  void _disconnectPort(_, __) async {
    _shouldProcessData = false;
    try {
      if (state.isEcgGenerating) {
        await _ecgDeviceService.stopEcgGeneration();
        printLog(message: 'ECG generation stopped');
      }

      await _ecgDeviceService.disconnectFromDevice();
      printLog(message: 'Disconnected via ECG Device Service');
    } catch (e) {
      printLog(message: 'ECG Device Service disconnection error: $e');
    }

    _cleanupOnDisconnection();
  }

  void _cleanupOnDisconnection() {
    _shouldProcessData = false;
    add(UpdateECGCaptureState(
        state.rebuild((u) => u..isEcgGenerating = false)));
  }

  void _handleDataReceived(String data) {
    if (!_shouldProcessData || data.isEmpty || state.isEcgGenerating) {
      try {
        _handleGenerationDataReceived(data);
      } catch (e) {
        printLog(message: 'Error in _handleDataReceived: $e');
      }
    } else {
      try {
        _sendBatchDataToJavaScript(data);
      } catch (e) {
        printLog(message: 'Error in _handleDataReceived: $e');
      }
    }
  }

  void _handleGenerationDataReceived(String data) {
    if (!_shouldProcessData || data.isEmpty || !state.isEcgGenerating) {
      return;
    }

    try {
      if (_webViewController == null) {
        return;
      }
      try {
        final js = '''
        try {
          if (typeof generateEcgImage === 'function') {
            generateEcgImage('$data');
          } else {
            console.error('generateEcgImage function not found');
          }
        } catch (e) {
          console.error('JS Error in generateEcgImage:', e);
        }
      ''';
        _webViewController!.evaluateJavascript(source: js);
        final List<dynamic> batch = json.decode(data);

        for (var sample in batch) {
          if (_generatedSampleBuffer.length < _maxGeneratedSamples) {
            _generatedSampleBuffer.add(sample.toString());
          }
        }
        if (_generatedSampleBuffer.length >= _maxGeneratedSamples) {
          printLog(message: '✅ 5000 ECG samples collected');
          _shouldProcessData = false;

          _send5000SamplesToJS();
        }
      } catch (e) {
        printLog(message: 'Error sending single data to JS: $e');
      }
    } catch (e) {
      printLog(message: 'Error in _handleGenerationDataReceived: $e');
    }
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

  void _deviceIdChangedEvent(DeviceIdChangedEvent event, _) =>
      add(UpdateECGCaptureState(
          state.rebuild((u) =>
          u
            ..deviceId = event.deviceId.trim()
            ..showDeviceIdError = false)));

  @override
  Future<void> close() {
    _shouldProcessData = false;
    _connectionStatusSubscription.cancel();
    _dataSubscription.cancel();
    _cleanupOnDisconnection();
    return super.close();
  }

  void _deviceConnectedChangeEvent(DeviceConnectedChangeEvent event, __) {
    if (event.status) {
      add(UpdateECGCaptureState(
          state.rebuild((u) async => u..isDeviceConnected = event.status)));
    } else {
      add(UpdateECGCaptureState(state.rebuild((u) async =>
      u
        ..isDeviceConnected = event.status
        ..isDeviceDataStreaming = event.status)));
      if (state.isEcgGenerating) {
        dispatchViewEvent(CloseScreen());
        add(ResetScreenEvent());
      } else if (state.isDeviceDataStreaming) {
        add(ResetScreenEvent());
      }
    }
  }

  void _deviceDataStreamingStatusEvent(DeviceDataStreamingStatusEvent event,
      __) =>
      add(UpdateECGCaptureState(
          state.rebuild((u) => u..isDeviceDataStreaming = event.status)));

  void _setAndroidWebViewControllerEvent(SetAndroidWebViewControllerEvent event,
      __) {
    add(UpdateECGCaptureState(state
        .rebuild((u) async => u..webViewController = event.webViewController)));
    add(SetupAndroidWebViewControllerEvent());
  }

  void _backButtonPressedEvent(_, __) =>
      dispatchViewEvent(NavigateScreen(AppRoutes.backDialog));

  void _closeScreenEvent(_, __) => dispatchViewEvent(CloseScreen());

  void _backTapYesEvent(_, __) async {
    dispatchViewEvent(CloseScreen());
    add(ResetScreenEvent());
  }

  void _checkDeviceConnectionStatusEvent(_, __) async {
    final isConnected = await _ecgAndroidDeviceService
        .isDeviceConnected(DeviceCommunicationType.usb);
    add(UpdateECGCaptureState(
        state.rebuild((u) => u..isDeviceConnected = isConnected)));
  }

  void _setupAndroidWebViewControllerEvent(_, __) async {
    final fileName = await _ecgAndroidDeviceService
        .getHTMLFileName(WaveFormType.plottingEcg);
    state.webViewController
      ?..addJavaScriptChannel('ECGGeneratedGraph',
          onMessageReceived: _onAndroidEcgImageReceived)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset(AppWebUrl.androidDirectory + fileName)
      ..setNavigationDelegate(
          NavigationDelegate(onPageFinished: _onPageFinished))
      ..clearLocalStorage()
      ..clearCache();
  }

  void _startStopDeviceEvent(_, __) async {
    if (state.isDeviceDataStreaming) {
      await _ecgAndroidDeviceService.stopDevice(DeviceCommunicationType.usb);
    } else {
      await _ecgAndroidDeviceService.startDevice(DeviceCommunicationType.usb);
    }
  }

  void _androidGenerateECGEvent(_, __) async {
    final fileName = await _ecgAndroidDeviceService
        .getHTMLFileName(WaveFormType.generateEcg);
    state.webViewController
        ?.loadFlutterAsset(AppWebUrl.androidDirectory + fileName);
    dispatchViewEvent(
        NavigateScreen(AppRoutes.generatingECGBottomSheet, data: true));
    add(UpdateECGCaptureState(
        state.rebuild((u) async => u..isEcgGenerating = true)));
  }

  void _setRawDataEvent(SetRawDataEvent event, __) =>
      add(UpdateECGCaptureState(state.rebuild((u) =>
      u
        ..isEcgGenerating = true
        ..rawEcgData = event.rawData)));

  void _resetScreenEvent(_, __) async {
    final fileName = await _ecgAndroidDeviceService
        .getHTMLFileName(WaveFormType.plottingEcg);
    state.webViewController
        ?.loadFlutterAsset(AppWebUrl.androidDirectory + fileName);
    add(UpdateECGCaptureState(state.rebuild((u) =>
    u
      ..isEcgGenerating = false
      ..isDeviceDataStreaming = false)));
    _ecgAndroidDeviceService.stopDevice(DeviceCommunicationType.usb);
    _ecgAndroidDeviceService.reset(DeviceCommunicationType.usb);
  }

  void _onAndroidEcgImageReceived(JavaScriptMessage message) async {
    final imageWithGraph =
    await _ecgAndroidDeviceService.base64ToImage(message.message);
    Uint8List ecgImageBytes = _convertBase64Image(imageWithGraph);
    add(UpdateECGCaptureState(state.rebuild((u) =>
    u
      ..ecgImage = imageWithGraph
      ..isEcgGenerating = false)));
    _ecgAndroidDeviceService.measurementsModel = state.measurementsModel;
    _ecgAndroidDeviceService.stopDevice(DeviceCommunicationType.usb);
    dispatchViewEvent(CloseScreen());
    dispatchViewEvent(NavigateScreen(
      AppRoutes.uploadECG,
      data: {
        'image': ecgImageBytes,
        'rawEcg': _generatedSampleBuffer,
        'deviceId': state.deviceId ?? '',
      },
    ));
  }

  void _onPageFinished(String url) async {
    printLog(message: '_onPageFinished::$url');
    final fileName = await _ecgAndroidDeviceService
        .getHTMLFileName(WaveFormType.generateEcg);
    if (url
        .split(Platform.pathSeparator)
        .last == fileName) {
      _ecgAndroidDeviceService
          .startGeneratingEcgGraph(DeviceCommunicationType.usb);
    }
  }

  void _setUpListener() {
    _ecgAndroidDeviceService.onGenerateEcgDataAvailableStream
        .listen((status) async {
      if (state.isEcgGenerating) {
        final javaScriptData = await _ecgAndroidDeviceService
            .getJavaScriptFunctionName(WaveFormType.generateEcg, status);
        state.webViewController?.runJavaScript(javaScriptData);
      }
    });

    _ecgAndroidDeviceService.plottingDataAvailableStream.listen((data) async {
      if (!state.isEcgGenerating) {
        final javaScriptData = await _ecgAndroidDeviceService
            .getJavaScriptFunctionName(WaveFormType.plottingEcg, data);
        state.webViewController?.runJavaScript(javaScriptData);
      }
    });

    _ecgAndroidDeviceService.usbStatusChangeStream
        .listen((status) => _listenUsbDataStream(status));

    _ecgAndroidDeviceService.onMeasurementDataStream.listen((measurementData) {
      final String value = measurementData;
      _listenMeasurementsStream(value);
    });
    _ecgAndroidDeviceService.onRecordedRawEcgDataStream.listen((rawData) {
      final String value = rawData;
      _listenEcgRawDataStream(value);
    });

    _dataSubscription =
        _ecgAndroidDeviceService.ecgStripGraphGeneratedStream.listen(
              (data) => _handleDataReceived(data),
          onError: (error) {
            printLog(message: 'Data stream error: $error');
          },
        );
  }

  void _listenMeasurementsStream(value) async {
    final List<MeasurementsModel> measurementsModelList =
    jsonDecode(value).map<MeasurementsModel>((item) {
      return MeasurementsModel.fromJson(item);
    }).toList();
    add(UpdateECGCaptureState(state
        .rebuild((u) async => u..measurementsModel = measurementsModelList)));
  }

  void _listenEcgRawDataStream(value) => add(SetRawDataEvent(rawData: value));

  void _listenUsbDataStream(value) {
    printLog(message: 'Device data status:::: $value');
    switch (value) {
      case ArtemUsbDeviceStatus.actionUsbDeviceAttached:
        add(DeviceConnectedChangeEvent(status: true));
      case ArtemUsbDeviceStatus.actionUsbDeviceDetached:
        add(DeviceConnectedChangeEvent(status: false));
      case ArtemUsbDeviceStatus.serialPortConnected:
        add(DeviceDataStreamingStatusEvent(status: true));
      case ArtemUsbDeviceStatus.serialPortClosed:
        add(DeviceDataStreamingStatusEvent(status: false));
      case ArtemUsbDeviceStatus.serialPortUnknown:
        dispatchViewEvent(DisplayMessage(
            type: DisplayMessageType.toast,
            message: AppLocalization
                .currentLocalization()
                .otherUsbDeviceConnectedMessage));
      default:
    }
  }
}