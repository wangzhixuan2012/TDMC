; TDMC Windows 安装包（Inno Setup 6）
; 用 ISCC 编译：ISCC.exe windows\installer.iss
; 产物：dist\tdmc_app-setup-v1.0.10.exe

#define MyAppName "TDMC"
#define MyAppVersion "1.0.10"
#define MyAppPublisher "TDMC"
#define MyAppExeName "tdmc_app.exe"

[Setup]
AppId={{8F4E4B16-3B7C-4B7A-9C3E-2D5F1A7C9E01}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\TDMC
DefaultGroupName=TDMC
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=tdmc_app-setup-v{#MyAppVersion}
SetupIconFile=runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
MinVersion=10.0

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"; Flags: checkedonce

[Files]
Source: "..\dist\windows-v1.0.10\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autodesktop}\TDMC"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon
Name: "{group}\TDMC"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{group}\Uninstall TDMC"; Filename: "{uninstallexe}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch TDMC"; Flags: nowait postinstall skipifsilent
