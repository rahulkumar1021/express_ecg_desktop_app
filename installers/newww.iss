; ===============================
; ExpressECG - Working Installer
; ===============================

#define MyAppName "ExpressECG"
#define MyAppVersion "1.0"
#define MyAppPublisher "Artem HealthTech"
#define MyAppExeName "flutter_express_ecg_desktop_app.exe"

[Setup]
AppId={{24B32A67-097E-4092-9B5B-48A6CEC7806C}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}

; Install without admin
DefaultDirName={localappdata}\{#MyAppName}
PrivilegesRequired=lowest

ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

DisableProgramGroupPage=yes

OutputDir=D:\flutter_workspace\flutter_express_ecg_desktop_app\installers
OutputBaseFilename=express_ecg_installer

SetupIconFile=D:\flutter_workspace\flutter_express_ecg_desktop_app\installers\ic_launcher-playstore.ico

SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create Desktop Icon"; Flags: unchecked

; ===============================
; COPY ALL FILES (MAIN FIX)
; ===============================
[Files]

Source: "D:\flutter_workspace\flutter_express_ecg_desktop_app\build\windows\x64\runner\Release\*"; \
DestDir: "{app}"; \
Flags: recursesubdirs createallsubdirs ignoreversion

; VC++ runtime
Source: "D:\flutter_workspace\flutter_express_ecg_desktop_app\installers\VC_redist.x64.exe"; \
DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Edge\WebView2"; \
ValueType: string; ValueName: "UserDataFolder"; \
ValueData: "{userappdata}\ExpressECG_WebView2"

[Code]
function IsVCRedistInstalled: Boolean;
var
  Version: String;
begin
  Result :=
    RegQueryStringValue(HKLM,
      'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
      'Version', Version)
    or
    RegQueryStringValue(HKLM,
      'SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
      'Version', Version);
end;

[Run]
Filename: "{tmp}\VC_redist.x64.exe"; \
Parameters: "/quiet /norestart"; \
Check: not IsVCRedistInstalled; \
StatusMsg: "Installing VC++ Runtime..."

Filename: "{app}\{#MyAppExeName}"; \
Description: "Launch {#MyAppName}"; \
Flags: nowait postinstall skipifsilent
