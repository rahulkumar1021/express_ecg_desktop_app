#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <memory>

#include "win32_window.h"
#include "native_ecg_device_api_impl.h"  // Add this include
#include "ecg_device_api.h"              // Add this include

class ECGSerialPortManager;

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window
{
public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject &project, std::shared_ptr<ECGSerialPortManager> serial_manager = nullptr);
  virtual ~FlutterWindow();
  
  // Remove duplicate declaration - keep only one
  flutter::BinaryMessenger *messenger();

protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

private:
  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // Shared ECG Serial Port Manager
  std::shared_ptr<ECGSerialPortManager> serial_manager_;
  
  // Store the flutter API instance to keep it alive
  std::unique_ptr<ecg_device_api::EcgDeviceStatusApi> flutter_api_;
  
  // Store the native API instance to keep it alive
  std::unique_ptr<ecg_device::NativeEcgDeviceApiImpl> native_api_;
};

#endif // RUNNER_FLUTTER_WINDOW_H_
