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

[Icons]
Name: "{group}\CSC SmartDesk"; Filename: "{app}\cscsmartdesk.exe"
Name: "{group}\Uninstall CSC SmartDesk"; Filename: "{uninstallexe}"
Name: "{autodesktop}\CSC SmartDesk"; Filename: "{app}\cscsmartdesk.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\cscsmartdesk.exe"; Description: "{cm:LaunchProgram,CSC SmartDesk}"; Flags: nowait postinstall skipifsilent
