; Instalador oficial FAPPS — Central de Atualização de Aplicativos
; Compilar com Inno Setup 6: iscc windows\installer\fapps_setup.iss

#define MyAppName "FAPPS"
#define MyAppFullName "FAPPS — Central de Atualização de Aplicativos"
#define MyAppVersion "1.3.0"
#define MyAppVersionCode "130"
#define MyAppPublisher "FAPPS Studio"
#define MyAppExeName "fapps.exe"

[Setup]
AppId={{8F9B3A1E-4C2D-4E7A-9B51-F47750000100}
AppName={#MyAppName}
AppVerName={#MyAppName} v{#MyAppVersion}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\FAPPS
DefaultGroupName={#MyAppName}
PrivilegesRequired=lowest
OutputDir=..\..\dist
OutputBaseFilename=FAPPS-v{#MyAppVersion}-Windows-Setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Tasks]
Name: "desktopicon"; Description: "Criar atalho na Área de Trabalho"; GroupDescription: "Atalhos adicionais:"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Desinstalar {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "DisplayName"; ValueData: "{#MyAppFullName}"; Flags: uninsdeletekey
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "DisplayVersion"; ValueData: "{#MyAppVersion}"
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: dword; ValueName: "VersionCode"; ValueData: {#MyAppVersionCode}
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "InstallLocation"; ValueData: "{app}"
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "ExecutablePath"; ValueData: "{app}\{#MyAppExeName}"
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "UninstallString"; ValueData: """{uninstallexe}"""

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Abrir {#MyAppName}"; Flags: nowait postinstall skipifsilent
