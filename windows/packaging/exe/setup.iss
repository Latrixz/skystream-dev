[Setup]
; Our own: the original's would install over it.
AppId={{F18B9CD1-8B14-4821-827E-FF888958EFD7}
AppName=SkyStream Dev
AppVersion={#AppVersion}
; Inno 6's default text; Inno 7's drops "version" from the Add/Remove Programs name.
AppVerName=SkyStream Dev version {#AppVersion}
AppPublisher=CS Asian
AppPublisherURL=https://github.com/Latrixz/skystream-dev
AppSupportURL=https://t.me/csasian
AppUpdatesURL=https://github.com/Latrixz/skystream-dev/releases
; For the one who installs it, without an administrator's password.
PrivilegesRequired=lowest
DefaultDirName={autopf}\SkyStream Dev
DefaultGroupName=SkyStream Dev
DisableProgramGroupPage=yes
OutputBaseFilename=SkyStream-Dev-Windows-{#AppArch}-Setup-{#AppVersion}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\..\runner\resources\app_icon.ico
; Installed files keep their real time; local times from a CI build in UTC put them hours ahead west of UTC.
TimeStampsInUTC=yes
#if AppArch == "x64"
  ArchitecturesAllowed=x64compatible
  ArchitecturesInstallIn64BitMode=x64compatible
#else
  ArchitecturesAllowed={#AppArch}
  ArchitecturesInstallIn64BitMode={#AppArch}
#endif

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#AppDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\SkyStream Dev"; Filename: "{app}\skystream.exe"
Name: "{autodesktop}\SkyStream Dev"; Filename: "{app}\skystream.exe"; Tasks: desktopicon

[Run]
; libVLC's plugin cache, made on the installed files: Inno rounds timestamps to
; two seconds, and libVLC trusts an entry only if the DLL's time and size match
; exactly. Without it the first player after launch loads all 360 plugins
; (spec 1.7).
Filename: "{app}\vlc-cache-gen.exe"; Parameters: """{app}\plugins"""; Flags: runhidden waituntilterminated
Filename: "{app}\skystream.exe"; Description: "{cm:LaunchProgram,SkyStream Dev}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: files; Name: "{app}\plugins\plugins.dat"
