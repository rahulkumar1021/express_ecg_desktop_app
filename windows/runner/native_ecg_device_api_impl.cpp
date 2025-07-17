#include "native_ecg_device_api_impl.h"
#include "LeadGenerater.cpp" // Include .cpp since you don't want a header

namespace ecg_device
{
    NativeEcgDeviceApiImpl::NativeEcgDeviceApiImpl()
    {
        leadGen = new LeadGenerater(); // ✅ Create once
    }

    NativeEcgDeviceApiImpl::~NativeEcgDeviceApiImpl()
    {
        delete leadGen; // ✅ Free on destruction
    }

    ErrorOr<std::string> NativeEcgDeviceApiImpl::FilterDataWithScaling(std::string data)
    {
        return leadGen->processLeadDataWithScaling(data); // ✅ Reuse instance
    }
} // namespace ecg_device
