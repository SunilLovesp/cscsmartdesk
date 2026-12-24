; Inno Setup script for CSC SmartDesk (Windows x64).
; Built by .github/workflows/windows-build.yml:
;   iscc /DAppVersion=1.0.0 /DSourceDir=<Release folder> windows\installer\CSCSmartDesk.iss
; Installs per machine into Program Files; customer data stays in the
; user's AppData and is not removed on uninstall.

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif
; Smart Browser needs the Microsoft Edge WebView2 Runtime (part of Windows 11
; and most up-to-date Windows 10 PCs). Pass /DWebView2Setup=<path to
; MicrosoftEdgeWebview2Setup.exe> to install it when it is missing.

[Setup]
AppId={{8D96AA1F-FDCB-4BD4-A247-F5F6A1D7A649}
AppName=CSC SmartDesk
AppVersion={#AppVersion}
AppPublisher=CSC SmartDesk
DefaultDirName={autopf}\CSC SmartDesk
DefaultGroupName=CSC SmartDesk
DisableProgramGroupPage=yes
OutputDir=..\..\build\installer
OutputBaseFilename=CSCSmartDesk-Setup-{#AppVersion}
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\cscsmartdesk.exe
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
WizardStyle=modern
PrivilegesRequired=admin

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
#ifdef WebView2Setup
Source: "{#WebView2Setup}"; DestDir: "{tmp}"; DestName: "MicrosoftEdgeWebview2Setup.exe"; Flags: deleteafterinstall; Check: not WebView2Installed
#endif

[Icons]
Name: "{group}\CSC SmartDesk"; Filename: "{app}\cscsmartdesk.exe"
Name: "{group}\Uninstall CSC SmartDesk"; Filename: "{uninstallexe}"
Name: "{autodesktop}\CSC SmartDesk"; Filename: "{app}\cscsmartdesk.exe"; Tasks: desktopicon

[Run]
#ifdef WebView2Setup
; Microsoft's bootstrapper downloads and installs the runtime. Offline, it
; fails quietly; Smart Browser then shows how to install WebView2.
Filename: "{tmp}\MicrosoftEdgeWebview2Setup.exe"; Parameters: "/silent /install"; StatusMsg: "Installing Microsoft Edge WebView2 Runtime (for Smart Browser)..."; Flags: waituntilterminated; Check: not WebView2Installed
#endif
Filename: "{app}\cscsmartdesk.exe"; Description: "{cm:LaunchProgram,CSC SmartDesk}"; Flags: nowait postinstall skipifsilent

[Code]
// The WebView2 Runtime is installed when Microsoft's EdgeUpdate client key
// has a version ("pv"), per machine or per user.
function WebView2Version(Root: Integer; Key: String): String;
begin
  if not RegQueryStringValue(Root, Key, 'pv', Result) then Result := '';
end;

function WebView2Installed: Boolean;
var
  V: String;
begin
  V := WebView2Version(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}');
  if (V = '') or (V = '0.0.0.0') then
    V := WebView2Version(HKCU, 'Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}');
  Result := (V <> '') and (V <> '0.0.0.0');
end;
