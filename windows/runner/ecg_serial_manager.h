#pragma once

#include <string>
#include <vector>
#include <list>
#include <thread>
#include <atomic>
#include <mutex>
#include <condition_variable>
#include <functional>
#include <chrono>
#include <windows.h>
#include "LeadGenerater.h"

class ECGSerialPortManager
{
public:
    using ConnectionStatusCallback = std::function<void(bool)>;
    using DataReceivedCallback = std::function<void(const std::string &)>;
    using HrMeasurementCallback = std::function<void(const std::string &)>; // MOVED HERE - BEFORE usage

    // Windows message constant for thread dispatch
    static const UINT WM_ECG_DATA = WM_USER + 100;

    ECGSerialPortManager();
    ~ECGSerialPortManager();

    bool connect();    // open COM port & start threads
    void disconnect(); // stop threads & close port
    bool isConnected() const;

    // Callback setters
    void setConnectionStatusCallback(ConnectionStatusCallback cb);
    void setDataReceivedCallback(DataReceivedCallback cb);
    void setHrMeasurementCallback(HrMeasurementCallback cb); // NOW COMPILES

    // Connection monitoring methods (for compatibility)
    void startConnectionMonitoring();
    void stopConnectionMonitoring();

    void calculateHrMeasurements();
    void startHrCalculation();

    // ECG Generation mode methods
    void startEcgGeneration();
    void stopEcgGeneration();
    bool isInGenerationMode() const;
    size_t getCollectedSamplesCount() const;

    // Public callback members (for external access)
    ConnectionStatusCallback connectionStatusCallback;
    DataReceivedCallback dataReceivedCallback;

private:
    // The three loops:
    void readLoop();
    void processingLoop();
    void batchSenderLoop();
    void connectionMonitorLoop();

    // Helpers:
    std::string findPortByVendorId(int vendorId);
    std::vector<std::vector<int>> usbEcgRawDataToSamples(const std::string &rawData);
    void usbEcgRawDataConversion(const char *bytes, size_t len);
    std::string cleanRawData(const std::string &rawData);       // New method
    std::vector<int> stringToIntVector(const std::string &str); // Updated
    std::vector<std::string> split(const std::string &str, char delimiter);
    std::string convertBatchToJsonArray(const std::vector<std::vector<double>> &batch); // Updated
    std::string vectorToString(const std::vector<double> &vec);
    std::string convertSampleToGenerationFormat(const std::vector<double> &sample); // New method
    std::string convertBatchToGenerationFormat(const std::vector<std::vector<double>> &batch);

    // HR measurement related members
    std::vector<std::vector<double>> unscaledSamples_; // For HR calculation (without scaling)
    mutable std::mutex unscaledSamplesMutex_;
    std::atomic<bool> isHrCalculationInProgress_{false};
    std::thread hrCalculationThread_;

    // Callback for HR measurement results
    HrMeasurementCallback hrMeasurementCallback_;

    // Serial handle & thread control
    HANDLE hSerial_{INVALID_HANDLE_VALUE};
    std::atomic<bool> connected_{false};
    std::atomic<bool> keepReading_{false};
    std::atomic<bool> keepProcessing_{false};
    std::atomic<bool> keepSending_{false};
    std::atomic<bool> keepMonitoring_{false};

    std::thread readThread_;
    std::thread processThread_;
    std::thread batchThread_;
    std::thread monitorThread_;

    // Synchronization & queues
    std::mutex rawDataMutex_;
    std::condition_variable rawDataCondition_;
    std::list<std::vector<int>> rawEcgLinkedList_;

    std::mutex procDataMutex_;
    std::list<std::vector<double>> processedDataLinkedList_;

    // Internal buffers for data conversion
    std::string sampleBuffer_;
    std::string dataBuffer_;

    // Private callback members (used internally)
    ConnectionStatusCallback connectionStatusCallback_;

    // ECG Generation mode members
    std::atomic<bool> isEcgGenerationMode_{false};
    std::vector<std::vector<double>> collectedSamples_;
    mutable std::mutex collectedSamplesMutex_; // Made mutable for const methods
    std::chrono::steady_clock::time_point lastGenerationSendTime_;

    LeadGenerater leadGenerator_;
};