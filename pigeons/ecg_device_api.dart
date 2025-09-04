import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/pigeon/ecg_device_api.g.dart',
  dartOptions: DartOptions(),
  cppOptions: CppOptions(namespace: 'ecg_device_api'),
  cppHeaderOut: 'windows/runner/ecg_device_api.h',
  cppSourceOut: 'windows/runner/ecg_device_api.cpp',
))
@HostApi()
abstract class EcgDeviceApi {
  @async
  bool connectToEcgDevice();

  @async
  void disconnectFromEcgDevice();

  @async
  bool isDeviceConnected();

  @async
  void startConnectionMonitoring();

  @async
  void stopConnectionMonitoring();

  @async
  void startEcgGeneration();

  @async
  void stopEcgGeneration();

  @async
  bool isInGenerationMode();

  @async
  int getCollectedSamplesCount();
}

@FlutterApi()
abstract class EcgDeviceStatusApi {
  void onConnectionStatusChanged(bool isConnected);
  void onDataReceived(String data);
  void onHrMeasurementReceived(String hrData);
}
