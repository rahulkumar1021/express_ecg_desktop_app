#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"
#include "native_ecg_device_api_impl.h"
#include "ecg_device_api.h"
#include "ecg_serial_manager.h"

// Global reference to ECG manager
ECGSerialPortManager *g_ecgManager = nullptr;

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command)
{
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent())
  {
    CreateAndAttachConsole();
  }

  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"Express ECG", origin, size))
  {
    return EXIT_FAILURE;
  }

  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0))
  {
    // Handle custom ECG data messages
    if (msg.message == ECGSerialPortManager::WM_ECG_DATA)
    {
      std::string *dataPtr = reinterpret_cast<std::string *>(msg.wParam);

      if (dataPtr && g_ecgManager)
      {
        // Direct access to public callback member
        if (g_ecgManager->dataReceivedCallback)
        {
          g_ecgManager->dataReceivedCallback(*dataPtr);
        }

        delete dataPtr;
      }

      continue;
    }

    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
