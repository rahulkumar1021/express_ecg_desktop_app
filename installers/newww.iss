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
; Enable uninstall
Uninstallable=yes
UninstallDisplayName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
CreateUninstallRegKey=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create Desktop Icon"; Flags: unchecked

; ===============================
; COPY ALL FILES
; ===============================
[Files]
Source: "D:\flutter_workspace\flutter_express_ecg_desktop_app\build\windows\x64\runner\Release\*"; \
  DestDir: "{app}"; \
  Flags: recursesubdirs createallsubdirs ignoreversion

; VC++ runtime
Source: "D:\flutter_workspace\flutter_express_ecg_desktop_app\installers\VC_redist.x64.exe"; \
  DestDir: "{tmp}"; \
  Flags: deleteafterinstall

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}";  Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Edge\WebView2"; \
  ValueType: string; ValueName: "UserDataFolder"; \
  ValueData: "{userappdata}\ExpressECG_WebView2"

; ===============================
; INSTALL - RUN
; ===============================
[Run]
Filename: "{tmp}\VC_redist.x64.exe"; \
  Parameters: "/quiet /norestart"; \
  Check: not IsVCRedistInstalled; \
  StatusMsg: "Installing VC++ Runtime..."

Filename: "{app}\{#MyAppExeName}"; \
  Description: "Launch {#MyAppName}"; \
  Flags: nowait postinstall skipifsilent

; ===============================
; UNINSTALL - DELETE ALL DATA
; ===============================
[UninstallRun]
; Delete Hive database + SharedPreferences
Filename: "cmd.exe"; \
  Parameters: "/C rmdir /S /Q ""{userappdata}\flutter_express_ecg_desktop_app"""; \
  Flags: runhidden; \
  RunOnceId: "DeleteHiveData"

; Delete WebView2 cache folder
Filename: "cmd.exe"; \
  Parameters: "/C rmdir /S /Q ""{userappdata}\ExpressECG_WebView2"""; \
  Flags: runhidden; \
  RunOnceId: "DeleteWebView2Data"

; Delete SharedPreferences registry key if any
Filename: "cmd.exe"; \
  Parameters: "/C reg delete ""HKCU\Software\flutter_express_ecg_desktop_app"" /f"; \
  Flags: runhidden; \
  RunOnceId: "DeleteRegistryKey"

; Delete WebView2 registry entry we added during install
Filename: "cmd.exe"; \
  Parameters: "/C reg delete ""HKCU\Software\Microsoft\Edge\WebView2"" /v UserDataFolder /f"; \
  Flags: runhidden; \
  RunOnceId: "DeleteWebView2RegKey"

[UninstallDelete]
; Delete install folder
Type: filesandordirs; Name: "{app}"
; Delete Hive + SharedPreferences AppData folder
Type: filesandordirs; Name: "{userappdata}\flutter_express_ecg_desktop_app"
; Delete WebView2 cache
Type: filesandordirs; Name: "{userappdata}\ExpressECG_WebView2"

; ===============================
; CODE SECTION
; ===============================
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

// Ask user if they want to delete all data on uninstall
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  ResultCode: Integer;
  Answer: Integer;
begin
  if CurUninstallStep = usUninstall then
  begin
    Answer := MsgBox(
      'Do you want to delete ALL app data?' + #13#10 + #13#10 +
      'This includes:' + #13#10 +
      '  - All patient records' + #13#10 +
      '  - Admin and user accounts' + #13#10 +
      '  - ECG reports and data' + #13#10 + #13#10 +
      'Click YES to delete everything (clean uninstall).' + #13#10 +
      'Click NO to keep your data (data will remain in AppData).',
      mbConfirmation,
      MB_YESNO
    );

    if Answer = IDYES then
    begin
      // Delete Hive database folder
      if DirExists(ExpandConstant('{userappdata}\flutter_express_ecg_desktop_app')) then
      begin
        Exec('cmd.exe',
          '/C rmdir /S /Q "' + ExpandConstant('{userappdata}\flutter_express_ecg_desktop_app') + '"',
          '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
      end;

      // Delete WebView2 cache folder
      if DirExists(ExpandConstant('{userappdata}\ExpressECG_WebView2')) then
      begin
        Exec('cmd.exe',
          '/C rmdir /S /Q "' + ExpandConstant('{userappdata}\ExpressECG_WebView2') + '"',
          '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
      end;

      // Delete registry keys
      RegDeleteKeyIncludingSubkeys(HKCU, 'Software\flutter_express_ecg_desktop_app');

      MsgBox('All app data has been deleted successfully.', mbInformation, MB_OK);
    end
    else
    begin
      MsgBox(
        'Your data has been kept.' + #13#10 +
        'Location: %APPDATA%\flutter_express_ecg_desktop_app',
        mbInformation,
        MB_OK
      );
    end;
  end;
end;
