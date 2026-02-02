import 'dart:async';
import 'dart:convert';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import '../../core/utils/transition_duration.dart';
import '../../pigeon/ecg_device_api.g.dart';

class EcgDeviceService implements EcgDeviceStatusApi {
  static final EcgDeviceService _instance = EcgDeviceService._internal();
  factory EcgDeviceService() => _instance;
  EcgDeviceService._internal();

  final EcgDeviceApi _ecgDeviceApi = EcgDeviceApi();
  final StreamController<bool> _connectionStatusController =
      StreamController<bool>.broadcast();
  final StreamController<String> _dataController =
      StreamController<String>.broadcast();
  final StreamController<List<String>> _plottingDataController =
      StreamController<List<String>>.broadcast();
  final StreamController<String> _generationDataController =
      StreamController<String>.broadcast();

  Map<String, dynamic> _measurements = {};

  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<String> get dataStream => _dataController.stream;
  Stream<List<String>> get plottingDataStream => _plottingDataController.stream;
  Stream<String> get generationDataStream => _generationDataController.stream;
  Map<String, dynamic> get measurements => _measurements;

  bool _isInitialized = false;
  bool _isInGenerationMode = false;
  bool get isInGenerationMode => _isInGenerationMode;

  Future<void> initialize() async {
    if (_isInitialized) return;

    EcgDeviceStatusApi.setUp(this);
    _isInitialized = true;
  }

  Future<bool> connectToDevice() async {
    try {
      final connected = await _ecgDeviceApi.connectToEcgDevice();
      if (connected) {
        await Future.delayed(TransitionDuration.medium);
        await _ecgDeviceApi.startConnectionMonitoring();
      }
      return connected;
    } catch (e) {
      printLog(message: 'ECG Device connection error: $e');
      return false;
    }
  }

  Future<void> disconnectFromDevice() async {
    try {
      if (_isInGenerationMode) {
        await stopEcgGeneration();
      }

      await _ecgDeviceApi.stopConnectionMonitoring();
      await _ecgDeviceApi.disconnectFromEcgDevice();
    } catch (e) {
      printLog(message: 'ECG Device disconnection error: $e');
    }
  }

  Future<void> startMonitoring() async {
    try {
      await _ecgDeviceApi.startConnectionMonitoring();
    } catch (e) {
      printLog(message: 'ECG Device monitoring start error: $e');
    }
  }

  Future<void> stopMonitoring() async {
    try {
      await _ecgDeviceApi.stopConnectionMonitoring();
    } catch (e) {
      printLog(message: 'ECG Device monitoring stop error: $e');
    }
  }

  Future<void> startEcgGeneration() async {
    try {
      _isInGenerationMode = true;
      await _ecgDeviceApi.startEcgGeneration();
    } catch (e) {
      _isInGenerationMode = false;
      printLog(message: 'ECG Device generation start error: $e');
      rethrow;
    }
  }

  Future<void> stopEcgGeneration() async {
    try {
      await _ecgDeviceApi.stopEcgGeneration();
      _isInGenerationMode = false;
      printLog(message: 'ECG generation mode stopped successfully');
    } catch (e) {
      printLog(message: 'ECG Device generation stop error: $e');
      _isInGenerationMode = false;
      rethrow;
    }
  }

  Future<bool> isDeviceInGenerationMode() async {
    try {
      final result = await _ecgDeviceApi.isInGenerationMode();
      _isInGenerationMode = result;
      return result;
    } catch (e) {
      printLog(message: 'ECG Device generation mode check error: $e');
      return false;
    }
  }

  Future<int> getCollectedSamplesCount() async {
    try {
      return await _ecgDeviceApi.getCollectedSamplesCount();
    } catch (e) {
      printLog(message: 'ECG Device collected samples count error: $e');
      return 0;
    }
  }

  @override
  void onConnectionStatusChanged(bool isConnected) {
    scheduleMicrotask(() {
      _connectionStatusController.add(isConnected);
    });
  }

  @override
  void onDataReceived(String data) {
    scheduleMicrotask(() {
      _dataController.add(data);
    });
  }

  void dispose() {
    _connectionStatusController.close();
    _dataController.close();
    _plottingDataController.close();
    _generationDataController.close();
    _isInitialized = false;
    _isInGenerationMode = false;
  }

  @override
  void onHrMeasurementReceived(String hrData) {
    try {
      _measurements = json.decode(hrData);
    } catch (e) {
      printLog(message: 'Error parsing HR measurement data: $e');

      if (hrData.contains('"error"')) {
        try {
          final errorData = json.decode(hrData);
          printLog(message: 'HR calculation error: ${errorData['error']}');
        } catch (_) {
          printLog(message: 'Failed to parse HR error data');
        }
      }
    }
  }
}
// 17395603