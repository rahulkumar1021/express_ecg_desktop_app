; ExpressECG Installation Script
; Generated and optimized for Flutter Windows App with WebView2

#define MyAppName "ExpressECG"
#define MyAppVersion "1.0"
#define MyAppPublisher "Artem HealthTech"
#define MyAppExeName "Express ECG.exe"

[Setup]
; NOTE: The value of AppId uniquely identifies this application.
AppId={{24B32A67-097E-4092-9B5B-48A6CEC7806C}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
; Install to user's local app data folder (no admin rights needed)
DefaultDirName={localappdata}\{#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
; Architecture settings for 64-bit Windows
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
; Allow installation without admin privileges
PrivilegesRequired=lowest
; Output settings
OutputDir=D:\flutter_workspace\flutter_express_ecg_desktop_app\installers
OutputBaseFilename=ExpressECG_Setup_v{#MyAppVersion}
SetupIconFile=D:\flutter_workspace\flutter_express_ecg_desktop_app\assets\icon\ic_launcher-playstore.ico
; Compression settings
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Visual settings
ShowLanguageDialog=auto
DisableWelcomePage=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Copy ALL files from Release folder including subdirectories
Source: "D:\flutter_workspace\flutter_express_ecg_desktop_app\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

; Include Visual C++ Redistributable installer
Source: "D:\flutter_workspace\flutter_express_ecg_desktop_app\installers\VC_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

; Include WebView2 Runtime installer (CRITICAL!)
Source: "D:\flutter_workspace\flutter_express_ecg_desktop_app\installers\MicrosoftEdgeWebview2Setup.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; Set WebView2 user data folder to avoid permission issues
Root: HKCU; Subkey: "Software\Microsoft\Edge\WebView2\{#MyAppName}"; ValueType: string; ValueName: "UserDataFolder"; ValueData: "{localappdata}\{#MyAppName}\WebView2Data"; Flags: uninsdeletekey

[Code]
// Check if Visual C++ Redistributable 2015-2022 is installed
function IsVCRedistInstalled: Boolean;
var
  Version: String;
  MajorVersion: Cardinal;
  MinorVersion: Cardinal;
begin
  Result := False;
  
  // Check 64-bit registry
  if RegQueryStringValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Version', Version) then
  begin
    Result := True;
  end
  else if RegQueryStringValue(HKLM, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Version', Version) then
  begin
    Result := True;
  end
  else if RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Version', Version) then
  begin
    Result := True;
  end;
end;

// Check if WebView2 Runtime is installed
function IsWebView2Installed: Boolean;
var
  Version: String;
begin
  Result := False;
  
  // Check multiple possible registry locations
  if RegQueryStringValue(HKLM64, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
  begin
    Result := True;
  end
  else if RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
  begin
    Result := True;
  end
  else if RegQueryStringValue(HKCU64, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
  begin
    Result := True;
  end
  else if RegQueryStringValue(HKCU, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
  begin
    Result := True;
  end;
end;

// Show custom message during installation
function InitializeSetup(): Boolean;
begin
  Result := True;
end;

[Run]
; Install Visual C++ Redistributable if not already installed
Filename: "{tmp}\VC_redist.x64.exe"; Parameters: "/quiet /norestart"; StatusMsg: "Installing Microsoft Visual C++ Redistributable (required)..."; Check: not IsVCRedistInstalled; Flags: waituntilterminated

; Install WebView2 Runtime if not already installed (CRITICAL!)
Filename: "{tmp}\MicrosoftEdgeWebview2Setup.exe"; Parameters: "/silent /install"; StatusMsg: "Installing Microsoft Edge WebView2 Runtime (required for web content)..."; Check: not IsWebView2Installed; Flags: waituntilterminated

; Launch the application after installation
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Clean up WebView2 user data on uninstall
Type: filesandordirs; Name: "{localappdata}\{#MyAppName}\WebView2Data"