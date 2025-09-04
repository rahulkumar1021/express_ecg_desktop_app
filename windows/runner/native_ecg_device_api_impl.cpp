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
    }

    NativeEcgDeviceApiImpl::~NativeEcgDeviceApiImpl()
    {

        // Clear global reference
        g_ecgManager = nullptr;

        delete leadGen;
        leadGen = nullptr;
    }

    void NativeEcgDeviceApiImpl::SetFlutterCallbacks(
        std::function<void(bool)> connectionCallback,
        std::function<void(const std::string &)> dataCallback,
            std::function<void(const std::string &)>
                hrMeasurementCallback)
    {
        flutterConnectionCallback = connectionCallback;
        flutterDataCallback = dataCallback;
        flutterHrMeasurementCallback = hrMeasurementCallback;
    }

    void NativeEcgDeviceApiImpl::setupEcgCallbacks()
    {
        if (!serialConn)
            return;

        // Set up connection status callback
        serialConn->setConnectionStatusCallback([this](bool isConnected)
                                                {
            if (flutterConnectionCallback) {
                flutterConnectionCallback(isConnected);
            } });

        // Set up data received callback
        serialConn->setDataReceivedCallback([this](const std::string &data)
                                            {
            if (flutterDataCallback) {
                flutterDataCallback(data);
            } });

        serialConn->setHrMeasurementCallback([this](const std::string &hrData)
                                             {
        if (flutterHrMeasurementCallback) {
            flutterHrMeasurementCallback(hrData);
        } });
    }

    void NativeEcgDeviceApiImpl::SetUp(flutter::BinaryMessenger *binary_messenger,
                                       NativeEcgDeviceApiImpl *api)
    {
        ecg_device_api::EcgDeviceApi::SetUp(binary_messenger, api);
    }

    // Existing method implementations
    void NativeEcgDeviceApiImpl::ConnectToEcgDevice(
        std::function<void(ecg_device_api::ErrorOr<bool> reply)> result)
    {

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::ErrorOr<bool>(false));
            return;
        }

        bool connectResult = serialConn->connect();
        result(ecg_device_api::ErrorOr<bool>(connectResult));
    }

    void NativeEcgDeviceApiImpl::DisconnectFromEcgDevice(
        std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result)
    {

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
        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        serialConn->stopConnectionMonitoring();
        result(std::nullopt);
    }

    void NativeEcgDeviceApiImpl::StartEcgGeneration(
        std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result)
    {

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        try
        {
            serialConn->startEcgGeneration();
            result(std::nullopt);
        }
        catch (const std::exception &e)
        {
            std::cerr << "[NATIVE API] ERROR starting ECG generation: " << e.what() << std::endl;
            result(ecg_device_api::FlutterError("START_GENERATION_ERROR", e.what()));
        }
    }

    void NativeEcgDeviceApiImpl::StopEcgGeneration(
        std::function<void(std::optional<ecg_device_api::FlutterError> reply)> result)
    {

        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        try
        {
            serialConn->stopEcgGeneration();
            result(std::nullopt);
        }
        catch (const std::exception &e)
        {
            std::cerr << "[NATIVE API] ERROR stopping ECG generation: " << e.what() << std::endl;
            result(ecg_device_api::FlutterError("STOP_GENERATION_ERROR", e.what()));
        }
    }

    void NativeEcgDeviceApiImpl::IsInGenerationMode(
        std::function<void(ecg_device_api::ErrorOr<bool> reply)> result)
    {
        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        try
        {
            bool isInGenMode = serialConn->isInGenerationMode();
            result(ecg_device_api::ErrorOr<bool>(isInGenMode));
        }
        catch (const std::exception &e)
        {
            std::cerr << "[NATIVE API] ERROR checking generation mode: " << e.what() << std::endl;
            result(ecg_device_api::FlutterError("GENERATION_MODE_CHECK_ERROR", e.what()));
        }
    }

    void NativeEcgDeviceApiImpl::GetCollectedSamplesCount(
        std::function<void(ecg_device_api::ErrorOr<int64_t> reply)> result)
    {
        if (!serialConn)
        {
            std::cerr << "[NATIVE API] ERROR: serialConn is null!" << std::endl;
            result(ecg_device_api::FlutterError("NULL_POINTER", "Serial connection is null"));
            return;
        }

        try
        {
            size_t count = serialConn->getCollectedSamplesCount();
            result(ecg_device_api::ErrorOr<int64_t>(static_cast<int64_t>(count)));
        }
        catch (const std::exception &e)
        {
            std::cerr << "[NATIVE API] ERROR getting samples count: " << e.what() << std::endl;
            result(ecg_device_api::FlutterError("SAMPLES_COUNT_ERROR", e.what()));
        }
    }
}