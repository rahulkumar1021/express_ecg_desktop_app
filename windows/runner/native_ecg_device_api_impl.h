#ifndef RUNNER_NATIVE_API_IMPL_H_
#define RUNNER_NATIVE_API_IMPL_H_

#include <memory>
#include <functional>
#include "ecg_device_api.h"
#include "ecg_serial_manager.h"

class LeadGenerater;

namespace ecg_device
{
    class NativeEcgDeviceApiImpl : public ecg_device_api::EcgDeviceApi
    {
    public:
        // Constructor takes shared_ptr to ensure same instance is used
        NativeEcgDeviceApiImpl(std::shared_ptr<ECGSerialPortManager> serial_manager);
        ~NativeEcgDeviceApiImpl();

        ECGSerialPortManager *GetSerialConn() { return serialConn.get(); }

        void ConnectToEcgDevice(
            std::function<void(ecg_device_api::ErrorOr<bool> reply)> result) override;

        void DisconnectFromEcgDevice(
            std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result) override;

        void IsDeviceConnected(
            std::function<void(ecg_device_api::ErrorOr<bool> reply)> result) override;

        void StartConnectionMonitoring(
            std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result) override;

        void StopConnectionMonitoring(
            std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result) override;

        void StartEcgGeneration(
            std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result) override;

        void StopEcgGeneration(
            std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result) override;

        void IsInGenerationMode(
            std::function<void(ecg_device_api::ErrorOr<bool> reply)> result) override;

        void GetCollectedSamplesCount(
            std::function<void(ecg_device_api::ErrorOr<int64_t> reply)> result) override;

        // Static setup method for registering with Flutter
        static void SetUp(flutter::BinaryMessenger *binary_messenger, NativeEcgDeviceApiImpl *api);

        // Method to set Flutter callbacks
        void SetFlutterCallbacks(
            std::function<void(bool)> connectionCallback,
            std::function<void(const std::string &)> dataCallback,
            std::function<void(const std::string &)> hrMeasurementCallback);

    private:
        LeadGenerater *leadGen;
        std::shared_ptr<ECGSerialPortManager> serialConn;

        // Flutter callbacks
        std::function<void(bool)> flutterConnectionCallback;
        std::function<void(const std::string &)> flutterDataCallback;
        std::function<void(const std::string &)> flutterHrMeasurementCallback;

        // Private method to setup ECG callbacks
        void setupEcgCallbacks();
    };
}

#endif 