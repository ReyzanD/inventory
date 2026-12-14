; BonInv — Windows installer wizard (Inno Setup 6).
;
; Build on Windows:
;   1. flutter build windows --release
;   2. installer\windows\vc_redist.x64.exe  (opsional, lihat catatan build)
;   3. Install Inno Setup 6 (https://jrsoftware.org/isdl.php)
;   4. iscc /DAppVersion=1.2.0 installer\windows\BonInv.iss
;   -> handoff\BonInv-1.2.0-windows-setup.exe
;
; Runtime VC++: boninv.exe dan flutter_windows.dll butuh Microsoft Visual C++
; 2015-2022 (x64). Windows tidak menyertakannya, jadi tanpa runtime itu aplikasi
; gagal dibuka dengan "VCRUNTIME140_1.dll was not found" - sebelum kode aplikasi
; mana pun berjalan. Wizard ini karena itu memeriksa registry, membungkus
; vc_redist.x64.exe bila berkasnya ada di folder ini (lalu memasangnya senyap),
; dan bila itu gagal menampilkan versi yang harus dipasang + tautan unduhannya.
; Semua pemeriksaannya ada di bagian Code di bawah.
;
; The wizard shows a welcome page, license/guide page, install location,
; shortcut choices, installs the bundle, then offers to run BonInv.
;
; Use Flutter 3.44.9 for the release build (CI pins it too). Indonesian.isl is
; not part of Inno Setup, so it is committed next to this script and read from
; there; keep it updated if the compiler reports missing messages.

#ifndef AppVersion
  #define AppVersion "1.2.0"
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
; Halaman info awal memakai teks biasa. Panduan lengkap dikirim sebagai HTML
; dan dibuka lewat browser, bukan Markdown mentah.
InfoBeforeFile=..\..\installer\windows\PANDUAN_SINGKAT.txt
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
Source: "..\..\docs\PANDUAN_PENGGUNA.html"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "..\..\docs\PANDUAN_PENGGUNA.md"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "..\..\installer\windows\CARA_INSTALL_WINDOWS.md"; DestDir: "{app}\docs"; Flags: ignoreversion skipifsourcedoesntexist
; Catatan rilis (semua versi, wildcard supaya tidak perlu diubah tiap rilis).
Source: "..\..\docs\RILIS_*.md"; DestDir: "{app}\docs"; Flags: ignoreversion skipifsourcedoesntexist
; Runtime VC++ 2015-2022 (x64). dontcopy: berkas ini tidak ditulis ke folder
; aplikasi, hanya diekstrak sementara saat dibutuhkan oleh bagian Code.
; skipifsourcedoesntexist: build tetap jalan bila berkas belum diunduh; wizard
; lalu hanya mengarahkan pengguna ke halaman unduhan Microsoft.
Source: "..\..\installer\windows\vc_redist.x64.exe"; Flags: dontcopy skipifsourcedoesntexist

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\Panduan Pengguna"; Filename: "{app}\docs\PANDUAN_PENGGUNA.html"
Name: "{group}\Panduan Pengguna"; Filename: "{app}\docs\PANDUAN_PENGGUNA.md"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon
Name: "{userappdata}\Microsoft\Internet Explorer\Quick Launch\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: quicklaunchicon

[Run]
; Check: jangan tawarkan membuka aplikasi yang pasti gagal start karena
; runtime VC++ belum ada (hanya mungkin bila pengguna memilih "tetap pasang").
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#StringChange(AppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent; Check: VCRedistReady

[UninstallDelete]
; BonInv keeps its data in %APPDATA%\com.bonanno.boninv. It is intentionally
; left in place so reinstalling restores the shop's data.
Type: filesandordirs; Name: "{app}\docs"

[Code]
// ---------------------------------------------------------------------------
// Prasyarat: Microsoft Visual C++ 2015-2022 Redistributable (x64)
//
// boninv.exe dan flutter_windows.dll memakai runtime MSVC yang tidak
// disertakan Windows. Tanpa runtime itu Windows gagal memuat aplikasi dengan
// pesan "VCRUNTIME140_1.dll was not found" - dan itu terjadi sebelum kode
// aplikasi mana pun berjalan, sehingga aplikasi sendiri tidak bisa menampilkan
// pesan yang berguna. Karena itu pemeriksaannya dilakukan wizard ini (Inno
// Setup sendiri tidak bergantung pada runtime MSVC).
//
// vcruntime140_1.dll baru ada sejak runtime versi 14.20 (Visual Studio 2019
// 16.0), jadi versi 14.0x yang lebih lama tetap dianggap belum memadai.
//
// Catatan: komentar Pascal Script memakai // atau { }, bukan ';'.
// ---------------------------------------------------------------------------
const
  VCRedistExe = 'vc_redist.x64.exe';
  VCRedistDownloadUrl = 'https://aka.ms/vs/17/release/vc_redist.x64.exe';
  VCRedistKey = 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64';
  VCRedistMinMinor = 20;
  VCRedistDesc = 'Microsoft Visual C++ 2015-2022 Redistributable (x64) versi 14.20 atau lebih baru (vc_redist.x64.exe)';

function QueryVCRedist(const RootKey: Integer): Boolean;
var
  Installed, Major, Minor: Cardinal;
begin
  Result := False;
  if not RegQueryDWordValue(RootKey, VCRedistKey, 'Installed', Installed) then
    Exit;
  if Installed <> 1 then
    Exit;
  if not RegQueryDWordValue(RootKey, VCRedistKey, 'Major', Major) then
    Exit;
  if not RegQueryDWordValue(RootKey, VCRedistKey, 'Minor', Minor) then
    Exit;
  Result := (Major > 14) or ((Major = 14) and (Minor >= VCRedistMinMinor));
end;

// Dipakai oleh [Run] lewat "Check:". True bila runtime VC++ x64 sudah siap.
// HKLM64 hanya boleh dibuka di Windows 64-bit, jadi diperiksa terpisah.
function VCRedistReady: Boolean;
begin
  Result := QueryVCRedist(HKLM32);
  if not Result then
  begin
    if IsWin64 then
      Result := QueryVCRedist(HKLM64);
  end;
  if not Result then
    Result := FileExists(ExpandConstant('{sys}\vcruntime140_1.dll'));
end;

function VCRedistTempPath: String;
begin
  Result := ExpandConstant('{tmp}\' + VCRedistExe);
end;

// Menjalankan vc_redist.x64.exe secara senyap. Setup BonInv biasanya berjalan
// tanpa hak administrator (PrivilegesRequired=lowest), jadi installer redist
// dijalankan dengan "runas" supaya Windows menampilkan prompt UAC.
function InstallVCRedistSilently: Boolean;
var
  Exe: String;
  ExitCode, ErrorCode: Integer;
  Started: Boolean;
begin
  Result := False;
  Exe := VCRedistTempPath;
  if not FileExists(Exe) then
    Exit;

  ExitCode := -1;
  if IsAdmin then
    Started := Exec(Exe, '/install /quiet /norestart', '', SW_SHOW,
      ewWaitUntilTerminated, ExitCode)
  else
    Started := ShellExec('runas', Exe, '/install /quiet /norestart', '',
      SW_SHOW, ewWaitUntilTerminated, ErrorCode);

  if not Started then
    Exit;

  // 0 = berhasil, 1638 = versi lebih baru sudah terpasang,
  // 3010 = berhasil tetapi perlu restart.
  Result := (ExitCode = 0) or (ExitCode = 1638) or (ExitCode = 3010);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Answer, ErrorCode, Attempt: Integer;
begin
  Result := '';

  if VCRedistReady then
    Exit;

  // vc_redist.x64.exe ikut dibungkus ke setup bila tersedia saat build.
  try
    ExtractTemporaryFile(VCRedistExe);
  except
    // Tidak ada di dalam setup - lanjut ke pesan di bawah.
  end;

  if InstallVCRedistSilently then
  begin
    // Registry kadang baru ter-update setelah proses selesai, jadi beri
    // kesempatan beberapa detik sebelum menyimpulkan gagal.
    Attempt := 1;
    while (Attempt <= 5) and (not VCRedistReady) do
    begin
      Sleep(1000);
      Attempt := Attempt + 1;
    end;
    if VCRedistReady then
      Exit;
  end;

  Answer := MsgBox(
    'BonInv membutuhkan ' + VCRedistDesc + ', dan komponen itu belum' + #13#10 +
    'terpasang di komputer ini.' + #13#10#13#10 +
    'Tanpa komponen tersebut BonInv akan gagal dibuka dengan pesan' + #13#10 +
    '"VCRUNTIME140_1.dll was not found".' + #13#10#13#10 +
    'Yes   = buka halaman unduhan Microsoft, lalu jalankan installer ini lagi' + #13#10 +
    '        setelah komponen tersebut terpasang' + #13#10 +
    'No    = tetap pasang BonInv sekarang (aplikasi belum bisa dibuka)' + #13#10 +
    'Cancel= batalkan instalasi',
    mbError, MB_YESNOCANCEL);

  if Answer = IDYES then
  begin
    ShellExec('open', VCRedistDownloadUrl, '', '', SW_SHOWNORMAL, ewNoWait,
      ErrorCode);
    Result := 'Pasang ' + VCRedistDesc + ' lebih dulu, lalu jalankan installer ini lagi.';
  end
  else if Answer = IDCANCEL then
    Result := 'Instalasi dibatalkan karena runtime Visual C++ belum terpasang.';
end;
