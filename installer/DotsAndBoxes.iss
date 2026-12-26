; Inno Setup script. Build the game with PyInstaller first; see docs/DEVELOPMENT.md.
#define AppName "Dots and Boxes"
#define AppVersion "1.5.0"
#define AppExe "DotsAndBoxes.exe"
#define AppUrl "https://github.com/edselleighton/DOTESANDBOXES1"

[Setup]
; Keep this AppId in every version so that a new installer upgrades the old one.
AppId={{6E0B4E0C-5C57-4B0E-9A53-2D1B7C0F8A15}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=edselleighton
AppPublisherURL={#AppUrl}
AppSupportURL={#AppUrl}/issues
VersionInfoVersion={#AppVersion}
; Installs for the current user, so no administrator prompt is needed.
PrivilegesRequired=lowest
DefaultDirName={autopf}\{#AppName}
DisableDirPage=no
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
SetupIconFile=..\assets\icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
OutputDir=..\dist
OutputBaseFilename=DotsAndBoxes-Setup-{#AppVersion}

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[InstallDelete]
; Clear the previous version's libraries so that upgrades leave nothing stale.
Type: filesandordirs; Name: "{app}\_internal"

[Files]
Source: "..\dist\DotsAndBoxes\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
