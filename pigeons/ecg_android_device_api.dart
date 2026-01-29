import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/pigeon/ecg_android_device_api.g.dart',
  javaOut: 'android/app/src/main/java/com/artem/flutter_express_ecg_desktop_app/EcgDeviceApi.java',
  javaOptions: JavaOptions(
    package: 'com.example.flutter_express_ecg_desktop_app',
    className: 'EcgDeviceApi',
  ),
))
enum ArtemUsbDeviceStatus {
  actionUsbDeviceAttached,
  actionUsbDeviceDetached,
  serialPortConnected,
  serialPortClosed,
  serialPortUnknown,
  serialPortPairing
}

enum BluetoothDeviceEvent {
  bluetoothNotEnabled,
  nearbyDevicesPermissionNotGranted,
  otherError,
  connectionSuccessful,
  connectionLost,
  startPlotting,
  stopPlotting
}

enum DeviceCommunicationType { usb, bluetooth }

enum ResponseType { success, failure }

enum WaveFormType { plottingEcg, generateEcg }

@HostApi()
abstract class EcgDeviceHostApi {
  void connectDeviceBluetooth();

  void disconnectDeviceBluetooth();

  void startDevice(DeviceCommunicationType type);

  void stopDevice(DeviceCommunicationType type);

  String getHTMLFileName(WaveFormType type);

  void startGeneratingEcgGraph(DeviceCommunicationType type);

  void reset(DeviceCommunicationType type);

  bool isDeviceConnected(DeviceCommunicationType type);

  String base64ToImage(String base64);

  String getJavaScriptFunctionName(WaveFormType type, String ecgSamples);

  String getLibraryVersion();

  void setCallBack(DeviceCommunicationType type);

  void startGeneratingEcgStrip(String rawEcgData, String separator);
}

@FlutterApi()
abstract class EcgDeviceFlutterApi {
  void onPlottingDataAvailable(String ecgSamples);

  void onUsbStatusChangeEvent(ArtemUsbDeviceStatus status);

  void onRecordedRawEcgData(String recordedRawEcgData);

  void onMeasurementData(String measurements);

  void onEcgStripGraphGenerated(String base64GraphImage);

  void onBluetoothDeviceEvent(BluetoothDeviceEvent event);

  void onGenerateEcgDataAvailable(String ecgSamples);
}
