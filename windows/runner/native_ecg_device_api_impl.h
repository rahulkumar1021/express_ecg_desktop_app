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

        // Getter for accessing the serial manager (if needed)
        ECGSerialPortManager *GetSerialConn() { return serialConn.get(); }

        // UPDATED: Override methods with correct async signatures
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

        // NEW: Add the new plotting data callback method
        void SetPlottingDataCallback(
            std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result) override;

        // Static setup method for registering with Flutter
        static void SetUp(flutter::BinaryMessenger *binary_messenger, NativeEcgDeviceApiImpl *api);

        // Method to set Flutter callbacks
        void SetFlutterCallbacks(
            std::function<void(bool)> connectionCallback,
            std::function<void(const std::string &)> dataCallback,
            std::function<void(const std::vector<std::string> &)> plottingCallback); // NEW: Add plotting callback

    private:
        LeadGenerater *leadGen;
        std::shared_ptr<ECGSerialPortManager> serialConn;

        // Flutter callbacks
        std::function<void(bool)> flutterConnectionCallback;
        std::function<void(const std::string &)> flutterDataCallback;
        std::function<void(const std::vector<std::string> &)> flutterPlottingCallback; // NEW

        // Private method to setup ECG callbacks
        void setupEcgCallbacks();
    };
}

#endif // RUNNER_NATIVE_API_IMPL_H_
