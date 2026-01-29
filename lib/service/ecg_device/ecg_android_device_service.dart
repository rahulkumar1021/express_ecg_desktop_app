import 'dart:async';

import '../../api/measurement_model.dart';
import '../../pigeon/ecg_android_device_api.g.dart';

class EcgAndroidDeviceService extends EcgDeviceFlutterApi {
  static final EcgAndroidDeviceService _instance = EcgAndroidDeviceService._internal();

  factory EcgAndroidDeviceService() => _instance;

  EcgAndroidDeviceService._internal() {
    initialize();
  }

  late final EcgDeviceHostApi _hostApi;
  bool _isInitialized = false;

  bool _isUsbDeviceRunning = false;
  bool _isBluetoothDeviceRunning = false;
  List<MeasurementsModel>? measurementsModel;

  final StreamController<ArtemUsbDeviceStatus>
      _usbStatusChangeStreamController =
      StreamController<ArtemUsbDeviceStatus>.broadcast();

  final StreamController<String> _onPlottingDataAvailableStreamController =
      StreamController<String>.broadcast();

  final StreamController<String> _onMeasurementDataStreamController =
      StreamController<String>.broadcast();
  final StreamController<String> _onRecordedRawEcgDataStreamController =
      StreamController<String>.broadcast();

  final StreamController<BluetoothDeviceEvent>
      _bluetoothDeviceEventStreamController =
      StreamController<BluetoothDeviceEvent>.broadcast();

  final StreamController<String> onEcgStripGraphGeneratedStreamController =
      StreamController<String>.broadcast();
  final StreamController<String> onGenerateEcgDataAvailableStreamController =
      StreamController<String>.broadcast();

  Stream<ArtemUsbDeviceStatus> get usbStatusChangeStream =>
      _usbStatusChangeStreamController.stream;

  Stream<String> get plottingDataAvailableStream =>
      _onPlottingDataAvailableStreamController.stream;

  Stream<String> get onMeasurementDataStream =>
      _onMeasurementDataStreamController.stream;

  Stream<String> get onRecordedRawEcgDataStream =>
      _onRecordedRawEcgDataStreamController.stream;

  Stream<BluetoothDeviceEvent> get bluetoothDeviceEventStream =>
      _bluetoothDeviceEventStreamController.stream;

  Stream<String> get ecgStripGraphGeneratedStream =>
      onEcgStripGraphGeneratedStreamController.stream;

  Stream<String> get onGenerateEcgDataAvailableStream =>
      onGenerateEcgDataAvailableStreamController.stream;

  void initialize() {
    if (!_isInitialized) {
      _hostApi = EcgDeviceHostApi();
      EcgDeviceFlutterApi.setUp(this);
      _isInitialized = true;
    }
  }

  Future<void> setCallBack(DeviceCommunicationType type) async {
    try {
      await _hostApi.setCallBack(type);
    } catch (e) {
      throw Exception('Failed to set callback: $e');
    }
  }

  Future<void> startDevice(DeviceCommunicationType type) async {
    try {
      await _hostApi.startDevice(type);
      if (type == DeviceCommunicationType.usb) {
        _isUsbDeviceRunning = true;
      } else {
        _isBluetoothDeviceRunning = true;
      }
    } catch (e) {
      throw Exception('Failed to start device: $e');
    }
  }

  Future<void> stopDevice(DeviceCommunicationType type) async {
    try {
      bool isConnected = await isDeviceConnected(type);
      if (isConnected) {
        await _hostApi.stopDevice(type);
      }
      if (type == DeviceCommunicationType.usb) {
        _isUsbDeviceRunning = false;
      } else {
        _isBluetoothDeviceRunning = false;
      }
    } catch (e) {
      if (e.toString().contains('NullPointerException')) {
        if (type == DeviceCommunicationType.usb) {
          _isUsbDeviceRunning = false;
          _usbStatusChangeStreamController
              .add(ArtemUsbDeviceStatus.serialPortClosed);
        } else {
          _isBluetoothDeviceRunning = false;
        }
      } else {
        throw Exception('Failed to stop device: $e');
      }
    }
  }

  Future<void> reset(DeviceCommunicationType type) async {
    try {
      await _hostApi.reset(type);
      if (type == DeviceCommunicationType.usb) {
        _isUsbDeviceRunning = false;
      } else {
        _isBluetoothDeviceRunning = false;
      }
    } catch (e) {
      throw Exception('Failed to reset device: $e');
    }
  }

  bool get isUsbDeviceRunning => _isUsbDeviceRunning;

  bool get isBluetoothDeviceRunning => _isBluetoothDeviceRunning;

  Future<String> base64ToImage(String base64) async {
    try {
      return await _hostApi.base64ToImage(base64);
    } catch (e) {
      throw Exception('Failed to convert base64 to image: $e');
    }
  }

  Future<void> startGeneratingEcgGraph(DeviceCommunicationType type) async {
    try {
      await _hostApi.startGeneratingEcgGraph(type);
    } catch (e) {
      throw Exception('Failed to start generating ECG graph: $e');
    }
  }

  Future<String> getJavaScriptFunctionName(
      WaveFormType type, String ecgSamples) async {
    try {
      return await _hostApi.getJavaScriptFunctionName(type, ecgSamples);
    } catch (e) {
      throw Exception('Failed to get plotting JS: $e');
    }
  }

  @override
  void onPlottingDataAvailable(String ecgSamples) =>
      _onPlottingDataAvailableStreamController.add(ecgSamples);

  void dispose() {
    _usbStatusChangeStreamController.close();
    _onPlottingDataAvailableStreamController.close();
    _onMeasurementDataStreamController.close();
    _onRecordedRawEcgDataStreamController.close();
    _bluetoothDeviceEventStreamController.close();
    onEcgStripGraphGeneratedStreamController.close();
  }

  @override
  void onUsbStatusChangeEvent(ArtemUsbDeviceStatus status) {
    _usbStatusChangeStreamController.add(status);
    switch (status) {
      case ArtemUsbDeviceStatus.serialPortConnected:
        break;
      case ArtemUsbDeviceStatus.serialPortClosed:
      case ArtemUsbDeviceStatus.actionUsbDeviceDetached:
        _isUsbDeviceRunning = false;
      default:
        break;
    }
  }

  Future<bool> isDeviceConnected(DeviceCommunicationType type) async {
    try {
      return await _hostApi.isDeviceConnected(type);
    } catch (e) {
      return false;
    }
  }

  Future<String> getHTMLFileName(WaveFormType type) async {
    try {
      return await _hostApi.getHTMLFileName(type);
    } catch (e) {
      throw Exception('Failed to get HTML file for ECG generation: $e');
    }
  }

  @override
  void onMeasurementData(String measurements) =>
      _onMeasurementDataStreamController.add(measurements);

  @override
  void onRecordedRawEcgData(String recordedRawEcgData) =>
      _onRecordedRawEcgDataStreamController.add(recordedRawEcgData);

  Future<void> connectDeviceBluetooth() async {
    try {
      await _hostApi.connectDeviceBluetooth();
    } catch (e) {
      throw Exception('Failed to connect bluetooth device: $e');
    }
  }

  Future<String> getLibraryVersion() async {
    try {
      return await _hostApi.getLibraryVersion();
    } catch (e) {
      throw Exception('Failed to get library version: $e');
    }
  }

  void startGeneratingEcgStrip(String rawEcgData, String separator) {
    try {
      _hostApi.startGeneratingEcgStrip(rawEcgData, separator);
    } catch (e) {
      throw Exception('Failed to start generating ECG strip: $e');
    }
  }

  @override
  void onBluetoothDeviceEvent(BluetoothDeviceEvent event) {
    _bluetoothDeviceEventStreamController.add(event);
    switch (event) {
      case BluetoothDeviceEvent.connectionSuccessful:
        break;
      case BluetoothDeviceEvent.connectionLost:
        _isBluetoothDeviceRunning = false;
      case BluetoothDeviceEvent.stopPlotting:
        _isBluetoothDeviceRunning = false;
      case BluetoothDeviceEvent.startPlotting:
        _isBluetoothDeviceRunning = true;
      default:
        break;
    }
  }

  @override
  void onEcgStripGraphGenerated(String base64GraphImage) =>
      onEcgStripGraphGeneratedStreamController.add(base64GraphImage);

  @override
  void onGenerateEcgDataAvailable(String ecgSamples) =>
      onGenerateEcgDataAvailableStreamController.add(ecgSamples);
}
