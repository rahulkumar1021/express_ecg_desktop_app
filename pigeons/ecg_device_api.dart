// Add this to your Pigeon definition file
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

  // Add this method for setting up plotting data callback
  @async
  void setPlottingDataCallback();
}

// Updated FlutterApi with the new plotting data callback
@FlutterApi()
abstract class EcgDeviceStatusApi {
  void onConnectionStatusChanged(bool isConnected);
  void onDataReceived(String data);

  // Add this callback for batch plotting data
  void onPlottingDataReceived(List<String> batch);
}
