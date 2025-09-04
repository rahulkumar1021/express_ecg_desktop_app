#include "flutter_window.h"

#include <optional>

#include "flutter/generated_plugin_registrant.h"
#include "native_ecg_device_api_impl.h"
#include "ecg_device_api.h"
#include "ecg_serial_manager.h"

FlutterWindow::FlutterWindow(const flutter::DartProject &project, std::shared_ptr<ECGSerialPortManager> serial_manager)
    : project_(project), serial_manager_(serial_manager) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate()
{
  if (!Win32Window::OnCreate())
  {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view())
  {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  // Use the shared serial_manager if provided, otherwise create a new one
  if (!serial_manager_)
  {
    serial_manager_ = std::make_shared<ECGSerialPortManager>();
  }

  // (1) Create NativeEcgDeviceApiImpl with the shared serial manager
  native_api_ = std::make_unique<ecg_device::NativeEcgDeviceApiImpl>(serial_manager_);
  ecg_device::NativeEcgDeviceApiImpl::SetUp(flutter_controller_->engine()->messenger(), native_api_.get());

  // (2) Setup the FlutterApi for native to Dart communication
  flutter_api_ = std::make_unique<ecg_device_api::EcgDeviceStatusApi>(
      flutter_controller_->engine()->messenger());

  // (3) Set all callbacks using the same manager object
  serial_manager_->setDataReceivedCallback(
      [api = flutter_api_.get()](const std::string &data)
      {
        api->OnDataReceived(
            data,
            []() {},
            [](const ecg_device_api::FlutterError &error)
            {
              std::cout << "[NATIVE] OnDataReceived ERROR: " << error.code() << ": " << error.message() << std::endl;
            });
      });

  serial_manager_->setConnectionStatusCallback(
      [api = flutter_api_.get()](bool connected)
      {
        api->OnConnectionStatusChanged(
            connected,
            []() {},
            [](const ecg_device_api::FlutterError &error)
            {
              std::cout << "[NATIVE] OnConnStatusChanged ERROR: " << error.code() << ": " << error.message() << std::endl;
            });
      });

  // ADD THIS - HR MEASUREMENT CALLBACK (THIS WAS MISSING!)
  serial_manager_->setHrMeasurementCallback(
      [api = flutter_api_.get()](const std::string &hrData)
      {
        std::cout << "[NATIVE] Sending HR data to Flutter: " << hrData << std::endl;
        api->OnHrMeasurementReceived(
            hrData,
            []()
            {
              std::cout << "[NATIVE] HR data sent to Flutter successfully" << std::endl;
            },
            [](const ecg_device_api::FlutterError &error)
            {
              std::cout << "[NATIVE] OnHrMeasurementReceived ERROR: " << error.code() << ": " << error.message() << std::endl;
            });
      });

  flutter_controller_->engine()->SetNextFrameCallback([&]()
                                                      { this->Show(); });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy()
{
  if (flutter_controller_)
  {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept
{
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_)
  {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result)
    {
      return *result;
    }
  }

  switch (message)
  {
  case WM_FONTCHANGE:
    flutter_controller_->engine()->ReloadSystemFonts();
    break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

flutter::BinaryMessenger *FlutterWindow::messenger()
{
  return flutter_controller_ ? flutter_controller_->engine()->messenger() : nullptr;
}