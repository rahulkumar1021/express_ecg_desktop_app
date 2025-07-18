import '../hive/model/patient_data_hive.dart';

class ExpressECGService {
  ExpressECGService();

  PatientDataHive? offlinePatientDataHive;
  bool isUSBDeviceConnected = false;
  bool isUSBDeviceDataStreaming = false;
  bool isBluetoothDeviceConnected = false;
  bool isUSBDevice = false;
}
