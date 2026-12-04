; BonInv — Windows installer wizard (Inno Setup 6).
;
; Build on Windows:
;   1. flutter build windows --release
;   2. Install Inno Setup 6 (https://jrsoftware.org/isdl.php)
;   3. iscc /DAppVersion=1.0.0 installer\windows\BonInv.iss
;   -> handoff\BonInv-1.0.0-windows-setup.exe
;
; The wizard shows a welcome page, license/guide page, install location,
; shortcut choices, installs the bundle, then offers to run BonInv.
;
; Use Flutter 3.44.9 for the release build (CI pins it too). Indonesian.isl is
; not part of Inno Setup, so it is committed next to this script and read from
; there; keep it updated if the compiler reports missing messages.

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

#define AppName "BonInv"
#define AppPublisher "Bonanno"
#define AppExe "boninv.exe"
#define AppId "{{9C6F8C26-6F2A-4E2B-9F5D-2B7A9E1C4D31}"

[Setup]
AppId={#AppId}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=no
OutputDir=..\..\handoff
OutputBaseFilename=BonInv-{#AppVersion}-windows-setup
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
InfoBeforeFile=..\..\docs\PANDUAN_PENGGUNA.md
MinVersion=10.0

[Languages]
; Inno Setup tidak menyertakan terjemahan Bahasa Indonesia, jadi berkas
; Indonesian.isl ikut disimpan di folder ini (sumber: jrsoftware/issrc,
; Files/Languages/Unofficial).
Name: "indonesian"; MessagesFile: "{#SourcePath}\Indonesian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce
Name: "quicklaunchicon"; Description: "{cm:CreateQuickLaunchIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\docs\PANDUAN_PENGGUNA.md"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "..\..\installer\windows\CARA_INSTALL_WINDOWS.md"; DestDir: "{app}\docs"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\Panduan Pengguna"; Filename: "{app}\docs\PANDUAN_PENGGUNA.md"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon
Name: "{userappdata}\Microsoft\Internet Explorer\Quick Launch\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: quicklaunchicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#StringChange(AppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; BonInv keeps its data in %APPDATA%\com.bonanno.boninv. It is intentionally
; left in place so reinstalling restores the shop's data.
Type: filesandordirs; Name: "{app}\docs"
