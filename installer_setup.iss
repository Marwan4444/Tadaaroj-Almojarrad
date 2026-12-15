; Inno Setup Script for Tadaaroj Almojarrad (تدرج المجرد)
; Designed & Developed by Eng. Marwan Elhebishy

#define MyAppName "تدرج المجرد"
#define MyAppNameEn "Tadaaroj Almojarrad"
#define MyAppVersion "1.1.0"
#define MyAppPublisher "Eng. Marwan Elhebishy"
#define MyAppExeName "tadaaroj_almojarrad.exe"
#define MyAppIcon "windows\runner\resources\app_icon.ico"

[Setup]
; Unique App ID (Generated for this application - independent from Tadaaroj Almoratab)
AppId={{7C4D2E81-9A5B-46F3-B2C7-1E8F04D9A6B3}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppNameEn}
DefaultGroupName={#MyAppName}
AllowNoIcons=yes
OutputDir=installer_output
OutputBaseFilename=Setup_Tadaaroj_Almojarrad_v1.1.0
SetupIconFile={#MyAppIcon}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
PrivilegesRequired=lowest

[Languages]
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce

[Files]
; All files and subfolders from the Flutter Release build
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Filename: "{app}\{#MyAppExeName}"; Flags: nowait postinstall skipifsilent
