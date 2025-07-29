#include "native_ecg_device_api_impl.h"
#include "LeadGenerater.h"
#include "ecg_serial_manager.h"
#include <iostream>

// Global reference for Windows message handler (declared in main.cpp)
extern ECGSerialPortManager *g_ecgManager;

namespace ecg_device
{
    NativeEcgDeviceApiImpl::NativeEcgDeviceApiImpl(std::shared_ptr<ECGSerialPortManager> serial_manager)
        : serialConn(serial_manager)
    {
        leadGen = new LeadGenerater();

        if (!serialConn)
        {
            throw std::runtime_error("NativeEcgDeviceApiImpl: serial_manager cannot be null");
        }

        // Set the global reference for Windows message handler
        g_ecgManager = serialConn.get();

        // Set up callbacks from ECG manager to forward to Flutter
        setupEcgCallbacks();

        std::cout << "[NATIVE API] Created with shared serial manager and global reference set" << std::endl;
    }

    NativeEcgDeviceApiImpl::~NativeEcgDeviceApiImpl()
    {
        std::cout << "[NATIVE API] Destructor called" << std::endl;

        // Clear global reference
        g_ecgManager = nullptr;

        delete leadGen;
        leadGen = nullptr;
    }

    void NativeEcgDeviceApiImpl::SetFlutterCallbacks(
        std::function<void(bool)> connectionCallback,
        std::function<void(const std::string &)> dataCallback,
        std::function<void(const std::vector<std::string> &)> plottingCallback)
    {
        flutterConnectionCallback = connectionCallback;
        flutterDataCallback = dataCallback;
        flutterPlottingCallback = plottingCallback; // NEW

        std::cout << "[NATIVE API] Flutter callbacks set" << std::endl;
    }

    void NativeEcgDeviceApiImpl::setupEcgCallbacks()
    {
        if (!serialConn)
            return;

        // Set up connection status callback
        serialConn->setConnectionStatusCallback([this](bool isConnected)
                                                {
            std::cout << "[NATIVE API] Connection status changed: " << isConnected << std::endl;
            if (flutterConnectionCallback) {
                flutterConnectionCallback(isConnected);
            } });

        // Set up data received callback
        serialConn->setDataReceivedCallback([this](const std::string &data)
                                            {
            if (flutterDataCallback) {
                flutterDataCallback(data);
            } });

        // NEW: Set up plotting data callback
        serialConn->setPlottingDataCallback([this](const std::vector<std::string> &batch)
                                            {
            if (flutterPlottingCallback) {
                flutterPlottingCallback(batch);
            } });

        std::cout << "[NATIVE API] ECG callbacks configured" << std::endl;
    }

    void NativeEcgDeviceApiImpl::SetUp(flutter::BinaryMessenger *binary_messenger,
                                       NativeEcgDeviceApiImpl *api)
    {
        std::cout << "[NATIVE API] Setting up API with Flutter messenger" << std::endl;
        ecg_device_api::EcgDeviceApi::SetUp(binary_messenger, api);
    }

    // UPDATED: Async method implementations
    void NativeEcgDeviceApiImpl::ConnectToEcgDevice(
        std::function<void(ecg_device_api::ErrorOr<bool> reply)> result)
    {
        std::cout << "[NATIVE API] ConnectToEcgDevice called" << std::endl;

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::ErrorOr<bool>(false));
            return;
        }

        bool connectResult = serialConn->connect();
        std::cout << "[NATIVE API] Connect result: " << connectResult << std::endl;
        result(ecg_device_api::ErrorOr<bool>(connectResult));
    }

    void NativeEcgDeviceApiImpl::DisconnectFromEcgDevice(
        std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result)
    {
        std::cout << "[NATIVE API] DisconnectFromEcgDevice called" << std::endl;

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        serialConn->disconnect();
        result(std::nullopt);
    }

    void NativeEcgDeviceApiImpl::IsDeviceConnected(
        std::function<void(ecg_device_api::ErrorOr<bool> reply)> result)
    {
        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::ErrorOr<bool>(false));
            return;
        }

        bool isConnected = serialConn->isConnected();
        result(ecg_device_api::ErrorOr<bool>(isConnected));
    }

    void NativeEcgDeviceApiImpl::StartConnectionMonitoring(
        std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result)
    {
        std::cout << "[NATIVE API] StartConnectionMonitoring called" << std::endl;

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        serialConn->startConnectionMonitoring();
        result(std::nullopt);
    }

    void NativeEcgDeviceApiImpl::StopConnectionMonitoring(
        std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result)
    {
        std::cout << "[NATIVE API] StopConnectionMonitoring called" << std::endl;

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        serialConn->stopConnectionMonitoring();
        result(std::nullopt);
    }

    // NEW: Implement the plotting data callback setup
    void NativeEcgDeviceApiImpl::SetPlottingDataCallback(
        std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result)
    {
        std::cout << "[NATIVE API] SetPlottingDataCallback called" << std::endl;

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        // The plotting callback is already set up in setupEcgCallbacks()
        // This method just confirms it's ready
        std::cout << "[NATIVE API] Plotting data callback is ready" << std::endl;
        result(std::nullopt);
    }
}
