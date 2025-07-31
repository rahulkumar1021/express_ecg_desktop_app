#include "ecg_serial_manager.h"
#include <SetupAPI.h>
#include <initguid.h>
#include <devguid.h>
#include <regstr.h>
#include <iostream>
#include <sstream>
#include <algorithm>
#include "EcgSample.h"

#pragma comment(lib, "setupapi.lib")

ECGSerialPortManager::ECGSerialPortManager() : leadGenerator_() {}

ECGSerialPortManager::~ECGSerialPortManager()
{
    disconnect();
}

void ECGSerialPortManager::setDataReceivedCallback(DataReceivedCallback cb)
{
    dataReceivedCallback = std::move(cb);
}

void ECGSerialPortManager::startConnectionMonitoring()
{
    if (keepMonitoring_)
    {
        return;
    }

    keepMonitoring_ = true;

    if (monitorThread_.joinable())
    {
        monitorThread_.join();
    }

    monitorThread_ = std::thread(&ECGSerialPortManager::connectionMonitorLoop, this);
}

void ECGSerialPortManager::stopConnectionMonitoring()
{
    keepMonitoring_ = false;
    if (monitorThread_.joinable())
    {
        monitorThread_.join();
    }
}

void ECGSerialPortManager::startEcgGeneration()
{

    // Clear any existing collected samples
    {
        std::lock_guard<std::mutex> lk(collectedSamplesMutex_);
        collectedSamples_.clear();
    }

    isEcgGenerationMode_ = true;
    lastGenerationSendTime_ = std::chrono::steady_clock::now();
}

void ECGSerialPortManager::stopEcgGeneration()
{

    isEcgGenerationMode_ = false;

    // Clear collected samples
    {
        std::lock_guard<std::mutex> lk(collectedSamplesMutex_);
        collectedSamples_.clear();
    }
}

bool ECGSerialPortManager::isInGenerationMode() const
{
    return isEcgGenerationMode_.load();
}

size_t ECGSerialPortManager::getCollectedSamplesCount() const
{
    std::lock_guard<std::mutex> lk(collectedSamplesMutex_);
    return collectedSamples_.size();
}

std::string ECGSerialPortManager::convertSampleToGenerationFormat(const std::vector<double> &sample)
{
    std::ostringstream oss;

    for (size_t i = 0; i < sample.size(); ++i)
    {
        oss << sample[i];
        if (i < sample.size() - 1)
        {
            oss << ",";
        }
    }

    return oss.str(); // Return CSV string, not JSON array
}

void ECGSerialPortManager::connectionMonitorLoop()
{
    bool lastConnectionState = connected_;

    while (keepMonitoring_)
    {
        bool currentConnectionState = connected_ && (hSerial_ != INVALID_HANDLE_VALUE);

        if (currentConnectionState != lastConnectionState)
        {

            if (connectionStatusCallback)
            {
                connectionStatusCallback(currentConnectionState);
            }

            lastConnectionState = currentConnectionState;
        }

        std::this_thread::sleep_for(std::chrono::milliseconds(500));
    }
}

void ECGSerialPortManager::setConnectionStatusCallback(ConnectionStatusCallback cb)
{
    connectionStatusCallback_ = std::move(cb);
    connectionStatusCallback = connectionStatusCallback_; // Also set the public member
}

bool ECGSerialPortManager::connect()
{
    if (connected_)
        disconnect();

    std::string port = findPortByVendorId(1155);
    if (port.empty())
    {
        std::cerr << "No ECG device found." << std::endl;
        return false;
    }

    hSerial_ = CreateFileA(
        port.c_str(),
        GENERIC_READ | GENERIC_WRITE,
        0, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);

    if (hSerial_ == INVALID_HANDLE_VALUE)
    {
        DWORD error = GetLastError();
        std::cerr << "Failed to open serial port. Error: " << error << std::endl;
        return false;
    }

    // Configure COM port parameters
    DCB dcb = {0};
    dcb.DCBlength = sizeof(dcb);
    if (!GetCommState(hSerial_, &dcb))
    {
        CloseHandle(hSerial_);
        hSerial_ = INVALID_HANDLE_VALUE;
        return false;
    }

    dcb.BaudRate = 500000;
    dcb.ByteSize = 8;
    dcb.StopBits = ONESTOPBIT;
    dcb.Parity = NOPARITY;

    if (!SetCommState(hSerial_, &dcb))
    {
        CloseHandle(hSerial_);
        hSerial_ = INVALID_HANDLE_VALUE;
        return false;
    }

    COMMTIMEOUTS timeouts = {0};
    timeouts.ReadIntervalTimeout = 100;
    timeouts.ReadTotalTimeoutConstant = 2000;
    timeouts.ReadTotalTimeoutMultiplier = 50;
    timeouts.WriteTotalTimeoutConstant = 1000;
    timeouts.WriteTotalTimeoutMultiplier = 10;

    if (!SetCommTimeouts(hSerial_, &timeouts))
    {
        CloseHandle(hSerial_);
        hSerial_ = INVALID_HANDLE_VALUE;
        return false;
    }

    // Mark connected and start all three threads
    connected_ = true;
    keepReading_ = true;
    keepProcessing_ = true;
    keepSending_ = true;

    // Clear any existing data
    {
        std::lock_guard<std::mutex> lk1(rawDataMutex_);
        rawEcgLinkedList_.clear();
    }
    {
        std::lock_guard<std::mutex> lk2(procDataMutex_);
        processedDataLinkedList_.clear();
    }

    // Start threads
    readThread_ = std::thread(&ECGSerialPortManager::readLoop, this);
    processThread_ = std::thread(&ECGSerialPortManager::processingLoop, this);
    batchThread_ = std::thread(&ECGSerialPortManager::batchSenderLoop, this);

    // Notify client
    if (connectionStatusCallback_)
    {
        connectionStatusCallback_(true);
    }

    return true;
}

void ECGSerialPortManager::disconnect()
{
    if (!connected_)
        return;

    // Stop ECG generation mode if active
    if (isEcgGenerationMode_.load())
    {
        stopEcgGeneration();
    }

    // Stop all threads
    keepReading_ = false;
    keepProcessing_ = false;
    keepSending_ = false;
    keepMonitoring_ = false;

    // Notify condition variables to wake up waiting threads
    rawDataCondition_.notify_all();

    // Wait for threads to finish
    if (readThread_.joinable())
        readThread_.join();
    if (processThread_.joinable())
        processThread_.join();
    if (batchThread_.joinable())
        batchThread_.join();
    if (monitorThread_.joinable())
        monitorThread_.join();

    // Close serial port
    if (hSerial_ != INVALID_HANDLE_VALUE)
    {
        CloseHandle(hSerial_);
        hSerial_ = INVALID_HANDLE_VALUE;
    }

    // Clear all data structures
    {
        std::lock_guard<std::mutex> lk1(rawDataMutex_);
        rawEcgLinkedList_.clear();
    }
    {
        std::lock_guard<std::mutex> lk2(procDataMutex_);
        processedDataLinkedList_.clear();
    }
    {
        std::lock_guard<std::mutex> lk3(collectedSamplesMutex_);
        collectedSamples_.clear();
    }

    // Clear internal buffers
    sampleBuffer_.clear();
    dataBuffer_.clear();

    connected_ = false;

    // Notify client
    if (connectionStatusCallback)
    {
        connectionStatusCallback(false);
    }

    std::cout << "ECG device disconnected." << std::endl;
}

bool ECGSerialPortManager::isConnected() const
{
    return connected_ && hSerial_ != INVALID_HANDLE_VALUE;
}

//----------------------------------------------------------------------
// 1) READ LOOP — decode raw bytes → samples → rawEcgLinkedList_
//----------------------------------------------------------------------
void ECGSerialPortManager::readLoop()
{
    const size_t BUFFER_SIZE = 512;
    char buffer[BUFFER_SIZE];
    DWORD bytesRead;
    int consecutiveErrors = 0;
    const int maxConsecutiveErrors = 3;

    while (keepReading_ && connected_)
    {
        if (hSerial_ == INVALID_HANDLE_VALUE)
        {
            std::cout << "Serial handle became invalid, stopping read loop." << std::endl;
            break;
        }

        memset(buffer, 0, BUFFER_SIZE);
        BOOL readSuccess = ReadFile(hSerial_, buffer, BUFFER_SIZE - 1, &bytesRead, NULL);

        if (readSuccess && bytesRead > 0)
        {
            consecutiveErrors = 0;
            buffer[std::min((size_t)bytesRead, BUFFER_SIZE - 1)] = '\0';

            try
            {
                usbEcgRawDataConversion(buffer, bytesRead);
            }
            catch (const std::exception &e)
            {
                std::cerr << "Exception processing ECG data: " << e.what() << std::endl;
                consecutiveErrors++;
            }
        }
        else if (!readSuccess)
        {
            DWORD error = GetLastError();
            consecutiveErrors++;

            switch (error)
            {
            case ERROR_OPERATION_ABORTED:
            case ERROR_BAD_COMMAND:
            case ERROR_DEVICE_NOT_CONNECTED:
            case ERROR_NOT_READY:
            case ERROR_ACCESS_DENIED:
            case ERROR_INVALID_HANDLE:
                connected_ = false;
                if (connectionStatusCallback_)
                    connectionStatusCallback_(false);
                return;

            case ERROR_TIMEOUT:
                // Timeout is normal, continue
                break;

            default:
                std::cerr << "ReadFile error: " << error << std::endl;
                if (consecutiveErrors >= maxConsecutiveErrors)
                {
                    std::cout << "Too many consecutive errors, disconnecting." << std::endl;
                    connected_ = false;
                    if (connectionStatusCallback_)
                        connectionStatusCallback_(false);
                    return;
                }
                break;
            }
        }

        if (consecutiveErrors >= maxConsecutiveErrors)
        {
            std::cout << "Too many consecutive errors, auto-disconnecting." << std::endl;
            connected_ = false;
            if (connectionStatusCallback_)
                connectionStatusCallback_(false);
            return;
        }

        std::this_thread::sleep_for(std::chrono::microseconds(50));
    }
}

//----------------------------------------------------------------------
// 2) PROCESSING LOOP — wait for raw samples → filter → processed list
//----------------------------------------------------------------------
void ECGSerialPortManager::processingLoop()
{
    size_t totalProcessed = 0;

    while (keepProcessing_)
    {
        std::vector<int> sample;
        bool hasData = false;

        {
            std::unique_lock<std::mutex> lk(rawDataMutex_);
            rawDataCondition_.wait(lk, [&]
                                   { return !rawEcgLinkedList_.empty() || !keepProcessing_; });

            if (!keepProcessing_)
                break;

            if (!rawEcgLinkedList_.empty())
            {
                sample = std::move(rawEcgLinkedList_.front());
                rawEcgLinkedList_.pop_front();
                hasData = true;

                // Limit raw data list size to prevent memory issues
                if (rawEcgLinkedList_.size() > 1000)
                {
                    while (rawEcgLinkedList_.size() > 500)
                    {
                        rawEcgLinkedList_.pop_front();
                    }
                    std::cout << "Trimmed raw data list to prevent memory overflow" << std::endl;
                }
            }
        }

        if (hasData)
        {
            try
            {
                EcgSample rawSample(sample);
                std::vector<double> filteredData = leadGenerator_.processLeadDataWithScaling(rawSample, true);

                if (!filteredData.empty())
                {
                    // Handle ECG generation mode
                    if (isEcgGenerationMode_.load())
                    {
                        std::lock_guard<std::mutex> lk(collectedSamplesMutex_);
                        if (collectedSamples_.size() < 5000)
                        {
                            collectedSamples_.push_back(filteredData);

                            if (collectedSamples_.size() >= 5000)
                            {
                            }
                        }
                    }

                    // Always add to processed data list (for both modes)
                    {
                        std::lock_guard<std::mutex> lk(procDataMutex_);
                        processedDataLinkedList_.push_back(std::move(filteredData));

                        // Limit processed data list size
                        if (processedDataLinkedList_.size() > 2000)
                        {
                            while (processedDataLinkedList_.size() > 1000)
                            {
                                processedDataLinkedList_.pop_front();
                            }
                            std::cout << "Trimmed processed data list to prevent memory overflow" << std::endl;
                        }
                    }

                    totalProcessed++;
                }
            }
            catch (const std::exception &e)
            {
                std::cerr << "Error in processing loop: " << e.what() << std::endl;
            }
        }
    }
}

//----------------------------------------------------------------------
// 3) BATCH SENDER — every 1 second drain processedDataLinkedList_ → Dart
//----------------------------------------------------------------------
void ECGSerialPortManager::batchSenderLoop()
{
    std::vector<std::vector<double>> generationBatch;
    generationBatch.reserve(200); // Reserve space for exactly 200 samples

    while (keepSending_)
    {
        std::this_thread::sleep_for(std::chrono::milliseconds(10)); // Much faster checking

        if (!keepSending_)
            break;

        bool isGenerationMode = isEcgGenerationMode_.load();

        if (isGenerationMode)
        {
            // Collect samples until we have exactly 200
            {
                std::lock_guard<std::mutex> lk1(collectedSamplesMutex_);
                std::lock_guard<std::mutex> lk2(procDataMutex_);

                // Add new processed samples to generation batch
                while (!processedDataLinkedList_.empty() && generationBatch.size() < 200)
                {
                    generationBatch.push_back(processedDataLinkedList_.front());
                    processedDataLinkedList_.pop_front();

                    // Also add to collected samples for the 5000 limit check
                    if (collectedSamples_.size() < 5000)
                    {
                        collectedSamples_.push_back(generationBatch.back());
                    }
                }
            }

            // Send exactly when we have 200 samples (like Java)
            if (generationBatch.size() == 200 && dataReceivedCallback)
            {
                std::string batchData = convertBatchToGenerationFormat(generationBatch);
                dataReceivedCallback(batchData);

                // Clear the batch (like Java's _listCollectingData.clear())
                generationBatch.clear();
            }
        }

        // Handle normal mode batch sending
        if (!isGenerationMode)
        {
            std::vector<std::vector<double>> batch;
            {
                std::lock_guard<std::mutex> lk(procDataMutex_);
                if (!processedDataLinkedList_.empty())
                {
                    batch.assign(processedDataLinkedList_.begin(), processedDataLinkedList_.end());
                    processedDataLinkedList_.clear();
                }
            }

            if (!batch.empty() && dataReceivedCallback)
            {
                std::string jsonArrayString = convertBatchToJsonArray(batch);
                dataReceivedCallback(jsonArrayString);
            }
        }
    }
}

std::string ECGSerialPortManager::convertBatchToGenerationFormat(const std::vector<std::vector<double>> &batch)
{
    std::ostringstream jsonArray;
    jsonArray << "[";

    for (size_t i = 0; i < batch.size(); ++i)
    {
        const std::vector<double> &sample = batch[i];

        jsonArray << "\"";
        for (size_t j = 0; j < sample.size(); ++j)
        {

            jsonArray << sample[j];
            if (j < sample.size() - 1)
                jsonArray << ",";
        }
        jsonArray << "\"";

        if (i < batch.size() - 1)
            jsonArray << ",";
    }

    jsonArray << "]";
    return jsonArray.str();
}

std::string ECGSerialPortManager::cleanRawData(const std::string &rawData)
{
    std::string cleanedData = rawData;

    // Remove 'A,' and ',@' and spaces - done once at data reception
    size_t pos;
    while ((pos = cleanedData.find("A,")) != std::string::npos)
        cleanedData.erase(pos, 2);
    while ((pos = cleanedData.find(",@")) != std::string::npos)
        cleanedData.erase(pos, 2);

    cleanedData.erase(std::remove(cleanedData.begin(), cleanedData.end(), ' '), cleanedData.end());

    if (!cleanedData.empty() && cleanedData[0] == ',')
        cleanedData = cleanedData.substr(1);
    if (!cleanedData.empty() && cleanedData[cleanedData.size() - 1] == ',')
        cleanedData.pop_back();

    return cleanedData;
}

// Add this new method to convert batch to JSON array
std::string ECGSerialPortManager::convertBatchToJsonArray(const std::vector<std::vector<double>> &batch)
{
    std::ostringstream jsonArray;
    jsonArray << "[";

    for (size_t i = 0; i < batch.size(); ++i)
    {
        const std::vector<double> &sample = batch[i];

        // Ensure exactly 12 values
        std::vector<double> values;
        values.reserve(12);

        for (size_t j = 0; j < 12; ++j)
        {
            if (j < sample.size())
            {
                values.push_back(sample[j]);
            }
            else
            {
                values.push_back(0.0);
            }
        }

        // Add sample as CSV string
        jsonArray << "\"";
        for (size_t j = 0; j < values.size(); ++j)
        {
            jsonArray << values[j];
            if (j < values.size() - 1)
                jsonArray << ",";
        }
        jsonArray << "\"";

        if (i < batch.size() - 1)
            jsonArray << ",";
    }

    jsonArray << "]";
    return jsonArray.str();
}

//----------------------------------------------------------------------
//  Data conversion and utility methods
//----------------------------------------------------------------------

void ECGSerialPortManager::usbEcgRawDataConversion(const char *rawEcgBytes, size_t length)
{
    if (rawEcgBytes == nullptr || length == 0 || length > 50000)
    {
        return;
    }

    try
    {
        std::string rawEcgData;
        rawEcgData.reserve(length);

        for (size_t i = 0; i < length; ++i)
        {
            char c = rawEcgBytes[i];
            if (std::isprint(c) || c == '\r' || c == '\n' || c == '@' || c == ',')
            {
                rawEcgData += c;
            }
        }

        if (!rawEcgData.empty())
        {
            std::vector<std::vector<int>> newSamples = usbEcgRawDataToSamples(rawEcgData);

            // Store in raw data linked list with synchronization
            {
                std::lock_guard<std::mutex> lk(rawDataMutex_);
                for (const auto &sample : newSamples)
                {
                    rawEcgLinkedList_.push_back(sample);
                }
            }

            // Notify processing thread
            rawDataCondition_.notify_one();
        }
    }
    catch (const std::exception &e)
    {
        std::cerr << "Exception in raw data conversion: " << e.what() << std::endl;
    }
}

std::vector<std::vector<int>> ECGSerialPortManager::usbEcgRawDataToSamples(const std::string &rawEcgData)
{
    std::vector<std::vector<int>> result;

    if (rawEcgData.empty() || rawEcgData.length() > 5000)
    {
        return result;
    }

    if (sampleBuffer_.length() + dataBuffer_.length() + rawEcgData.length() > 1024)
    {
        sampleBuffer_.clear();
        dataBuffer_.clear();
    }

    try
    {
        sampleBuffer_ += dataBuffer_ + rawEcgData;
    }
    catch (const std::exception &e)
    {
        std::cerr << "Error appending data: " << e.what() << std::endl;
        sampleBuffer_.clear();
        dataBuffer_.clear();
        return result;
    }

    if (sampleBuffer_.find('@') != std::string::npos)
    {
        std::vector<std::string> sampleList = split(sampleBuffer_, '@');

        if (!sampleList.empty())
        {
            dataBuffer_ = sampleList.back();
            sampleList.pop_back();
        }

        for (const std::string &sampleStr : sampleList)
        {
            if (sampleStr.length() > 5 && sampleStr.length() < 100)
            {
                // Clean the data here before converting to vector
                std::string cleanedSample = cleanRawData(sampleStr);
                std::vector<int> sample = stringToIntVector(cleanedSample);

                if (sample.size() == 8)
                {
                    result.push_back(sample);
                }
            }

            if (result.size() > 50)
            {
                break;
            }
        }

        sampleBuffer_.clear();
    }

    return result;
}

std::string ECGSerialPortManager::vectorToString(const std::vector<double> &vec)
{
    if (vec.empty())
    {
        return "";
    }

    std::ostringstream oss;
    for (size_t i = 0; i < vec.size(); ++i)
    {
        oss << vec[i];
        if (i != vec.size() - 1)
        {
            oss << ",";
        }
    }

    return oss.str();
}

std::vector<int> ECGSerialPortManager::stringToIntVector(const std::string &str)
{
    std::vector<int> result;

    if (str.empty() || str.length() > 1000)
    {
        return result;
    }

    std::istringstream iss(str);
    std::string token;

    while (std::getline(iss, token, ',') && result.size() < 20)
    {
        token.erase(std::remove_if(token.begin(), token.end(), ::isspace), token.end());

        if (!token.empty() && token.length() < 15)
        {
            try
            {
                bool isValidNumber = true;
                for (char c : token)
                {
                    if (!std::isdigit(c) && c != '-' && c != '+')
                    {
                        isValidNumber = false;
                        break;
                    }
                }

                if (isValidNumber)
                {
                    long long value = std::stoll(token);
                    if (value >= INT_MIN && value <= INT_MAX)
                    {
                        result.push_back(static_cast<int>(value));
                    }
                }
            }
            catch (const std::exception &)
            {
                continue;
            }
        }
    }

    return result;
}

std::vector<std::string> ECGSerialPortManager::split(const std::string &str, char delimiter)
{
    std::vector<std::string> tokens;

    if (str.empty() || str.length() > 2048)
    {
        return tokens;
    }

    std::istringstream iss(str);
    std::string token;

    while (std::getline(iss, token, delimiter) && tokens.size() < 1000)
    {
        if (token.length() < 10000)
        {
            tokens.push_back(token);
        }
    }

    return tokens;
}

std::string ECGSerialPortManager::findPortByVendorId(int vendorId)
{
    HDEVINFO hDevInfo = SetupDiGetClassDevs(&GUID_DEVCLASS_PORTS, NULL, NULL, DIGCF_PRESENT);
    if (hDevInfo == INVALID_HANDLE_VALUE)
    {
        return "";
    }

    SP_DEVINFO_DATA devInfoData;
    devInfoData.cbSize = sizeof(SP_DEVINFO_DATA);

    for (int i = 0; SetupDiEnumDeviceInfo(hDevInfo, i, &devInfoData); ++i)
    {
        CHAR buffer[256];
        if (SetupDiGetDeviceRegistryPropertyA(hDevInfo, &devInfoData, SPDRP_HARDWAREID, NULL, (PBYTE)buffer, sizeof(buffer), NULL))
        {
            std::string hwId(buffer);

            if (hwId.find("VID_0483") != std::string::npos)
            {
                if (SetupDiGetDeviceRegistryPropertyA(hDevInfo, &devInfoData, SPDRP_FRIENDLYNAME, NULL, (PBYTE)buffer, sizeof(buffer), NULL))
                {
                    std::string friendlyName(buffer);
                    size_t start = friendlyName.find("(COM");
                    if (start != std::string::npos)
                    {
                        size_t end = friendlyName.find(")", start);
                        if (end != std::string::npos)
                        {
                            std::string port = "\\\\.\\" + friendlyName.substr(start + 1, end - start - 1);
                            SetupDiDestroyDeviceInfoList(hDevInfo);
                            return port;
                        }
                    }
                }
            }
        }
    }

    SetupDiDestroyDeviceInfoList(hDevInfo);
    return "";
}
