import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
    dartOut: 'lib/pigeon/ecg_device_api.g.dart',
    dartPackageName: 'com.android.application',
    cppHeaderOut: 'windows/runner/ecg_device_api.h',
    cppSourceOut: 'windows/runner/ecg_device_api.cpp',
    cppOptions: CppOptions(namespace: 'ecg_device')))
@HostApi()
abstract class EcgDeviceApi {
  String filterDataWithScaling(String data);
}
