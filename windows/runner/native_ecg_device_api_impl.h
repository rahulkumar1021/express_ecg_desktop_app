#ifndef RUNNER_NATIVE_API_IMPL_H_
#define RUNNER_NATIVE_API_IMPL_H_

#include "ecg_device_api.h"
class LeadGenerater; // forward declaration

namespace ecg_device
{
    class NativeEcgDeviceApiImpl : public EcgDeviceApi
    {
    public:
        NativeEcgDeviceApiImpl();
        ~NativeEcgDeviceApiImpl();

        ErrorOr<std::string> FilterDataWithScaling(std::string data) override;

    private:
        LeadGenerater *leadGen;
    };

} // namespace ecg_device

#endif
