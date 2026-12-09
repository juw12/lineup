; Lineup for Windows - per-user installer (no admin rights). build.py compiles it with:
;   iscc /DAppVersion=1.0.0 /DSourceDir=<dist\Lineup> /DOutputDir=<dist> /DIconFile=<build\lineup.ico> lineup.iss
; Installs to %LOCALAPPDATA%\Programs\Lineup, adds Lineup to the Start menu (and optionally the desktop) and lists it
; in Settings > Apps. The window keeps its data (what you saved in it) in %LOCALAPPDATA%\Lineup, which
; uninstalling leaves in place so a reinstall finds it again.

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "dist\Lineup"
#endif
#ifndef OutputDir
  #define OutputDir "dist"
#endif
#ifndef IconFile
  #define IconFile "build\lineup.ico"
#endif

[Setup]
AppId={{2FE5205E-80A7-5F5B-AA71-002B0187D645}
AppName=Lineup
AppVersion={#AppVersion}
AppVerName=Lineup {#AppVersion}
AppPublisher=Juwen Lie
AppPublisherURL=https://juw12.github.io/lineup/
AppSupportURL=https://github.com/juw12/lineup
DefaultDirName={autopf}\Lineup
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir={#OutputDir}
OutputBaseFilename=Lineup-Windows-Setup
SetupIconFile={#IconFile}
UninstallDisplayIcon={app}\Lineup.exe
UninstallDisplayName=Lineup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=no
SetupLogging=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\Lineup"; Filename: "{app}\Lineup.exe"; Comment: "Six role agents for OpenCode that pick their own models"
Name: "{userdesktop}\Lineup"; Filename: "{app}\Lineup.exe"; Comment: "Six role agents for OpenCode that pick their own models"; Tasks: desktopicon

[Run]
Filename: "{app}\Lineup.exe"; Description: "{cm:LaunchProgram,Lineup}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{app}\Lineup.exe"; Parameters: "--stop"; Flags: runhidden waituntilterminated; RunOnceId: "StopLineup"

[Code]
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Result := '';
  { Updating: close an open Lineup window first so its files can be replaced. }
  if FileExists(ExpandConstant('{app}\Lineup.exe')) then
    Exec(ExpandConstant('{app}\Lineup.exe'), '--stop', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Attempt: Integer;
  Folder: String;
begin
  { Lineup.exe ran from this folder a moment ago (--stop above, or a window that was just closed). Windows can
    hold its runtime files for a second or two after it ends, and they would stay behind. Try again for up to
    ten seconds. Only the app's own _internal folder is removed this way, never anything else in the folder;
    what a person saved is kept outside this folder and stays. }
  if CurUninstallStep <> usPostUninstall then
    Exit;
  Folder := ExpandConstant('{app}');
  for Attempt := 1 to 20 do
  begin
    if not DirExists(Folder) then
      Break;
    Sleep(500);
    DelTree(Folder + '\_internal', True, True, True);
    RemoveDir(Folder);
  end;
end;
