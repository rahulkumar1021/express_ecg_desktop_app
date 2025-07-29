import 'dart:async';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import '../../pigeon/ecg_device_api.g.dart';

class EcgDeviceService implements EcgDeviceStatusApi {
  static final EcgDeviceService _instance = EcgDeviceService._internal();
  factory EcgDeviceService() => _instance;
  EcgDeviceService._internal();

  final EcgDeviceApi _ecgDeviceApi = EcgDeviceApi();

  // Stream controllers for data
  final StreamController<bool> _connectionStatusController =
      StreamController<bool>.broadcast();
  final StreamController<String> _dataController =
      StreamController<String>.broadcast();
  final StreamController<List<String>> _plottingDataController =
      StreamController<List<String>>.broadcast();

  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<String> get dataStream => _dataController.stream;
  Stream<List<String>> get plottingDataStream => _plottingDataController.stream;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    EcgDeviceStatusApi.setUp(this);
    _isInitialized = true;
  }

  Future<bool> connectToDevice() async {
    try {
      final connected = await _ecgDeviceApi.connectToEcgDevice();
      if (connected) {
        await _ecgDeviceApi.setPlottingDataCallback();
        await Future.delayed(const Duration(milliseconds: 500));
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

  Future<void> setPlottingCallback() async {
    try {
      await _ecgDeviceApi.setPlottingDataCallback();
    } catch (e) {
      printLog(message: 'ECG Device plotting callback error: $e');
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

  @override
  void onPlottingDataReceived(List<String> batch) {
    scheduleMicrotask(() {
      _plottingDataController.add(batch);
    });
  }

  void dispose() {
    _connectionStatusController.close();
    _dataController.close();
    _plottingDataController.close();
    _isInitialized = false;
  }
}
