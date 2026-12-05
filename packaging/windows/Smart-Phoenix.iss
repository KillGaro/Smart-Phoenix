; Smart-Phoenix for Windows: a per-user installer (no administrator needed) built by tools/make-windows-installer.ps1.
;
; The install folder is selectable. The installer stores it in HKCU\\Software\\Smart-Phoenix\\InstallDir,
; which AppPaths.InstallDir reads so the self-updater replaces the copy in the selected folder.
; Settings (%APPDATA%\Smart-Phoenix) and the log are kept when Smart-Phoenix is uninstalled, as scripts\uninstall.ps1 does without -Purge.
;
; Needs Inno Setup 6.3 or later (ArchitecturesAllowed=x64compatible). Defines passed with /D:
;   AppVersion     the release version, e.g. 0.9.28
;   SourceExe      the published SmartPhoenixAgent.exe (signed, when the release signs it)
;   SourceNotices  THIRD-PARTY-NOTICES.txt
;   OutDir         where Smart-Phoenix-<version>-win-x64-setup.exe is written

#ifndef AppVersion
  #error Pass /DAppVersion=x.y.z
#endif
#ifndef SourceExe
  #error Pass /DSourceExe=path\to\SmartPhoenixAgent.exe
#endif
#ifndef SourceNotices
  #error Pass /DSourceNotices=path\to\THIRD-PARTY-NOTICES.txt
#endif
#ifndef SourceWebView2Loader
  #error Pass /DSourceWebView2Loader=path\to\WebView2Loader.dll
#endif
#ifndef OutDir
  #define OutDir "."
#endif

[Setup]
; never change: it is how a later installer recognises (and upgrades) this one
AppId={{F4854D0A-0000-4AB6-A333-D4E0280DCB74}
AppName=Smart-Phoenix
AppVersion={#AppVersion}
AppVerName=Smart-Phoenix {#AppVersion}
AppPublisher=Smart-Phoenix
AppPublisherURL=https://github.com/KillGaro/Smart-Phoenix
AppSupportURL=https://github.com/KillGaro/Smart-Phoenix/issues
AppUpdatesURL=https://github.com/KillGaro/Smart-Phoenix/releases
DefaultDirName={localappdata}\Smart-Phoenix
DisableDirPage=no
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutDir}
OutputBaseFilename=Smart-Phoenix-{#AppVersion}-win-x64-setup
SetupIconFile=..\..\agent\SmartPhoenix.Agent\smart-phoenix.ico
UninstallDisplayIcon={app}\SmartPhoenixAgent.exe
UninstallDisplayName=Smart-Phoenix
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
WizardImageFile=..\..\branding\installer-wizard.bmp
WizardSmallImageFile=..\..\branding\installer-small.bmp
WizardImageStretch=no
WizardSizePercent=110
WizardImageBackColor=clNavy
WizardSmallImageBackColor=clNavy
; the agent is stopped by hand (see [Code]); the Restart Manager would ask the user to close it
; Setup restores the last install's tasks over /TASKS, so a task could never be unticked from the command line
UsePreviousTasks=no
CloseApplications=no
RestartApplications=no

[Tasks]
Name: "autostart"; Description: "Start Smart-Phoenix with Windows"; Flags: unchecked
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "{#SourceExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceNotices}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceWebView2Loader}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
; the same shortcuts scripts\install.ps1 and the tray menu make, so they recognise each other
Name: "{userprograms}\Smart-Phoenix"; Filename: "{app}\SmartPhoenixAgent.exe"; WorkingDir: "{app}"; Comment: "Smart-Phoenix agent"
Name: "{autodesktop}\Smart-Phoenix"; Filename: "{app}\SmartPhoenixAgent.exe"; WorkingDir: "{app}"; Comment: "Smart-Phoenix agent"; Tasks: desktopicon
Name: "{userstartup}\Smart-Phoenix"; Filename: "{app}\SmartPhoenixAgent.exe"; WorkingDir: "{app}"; Comment: "Smart-Phoenix agent"; Tasks: autostart

[Registry]
; AppPaths.InstallDir reads this value so self-updates target the selected installation directory.
Root: HKCU; Subkey: "Software\Smart-Phoenix"; ValueType: string; ValueName: "InstallDir"; ValueData: "{app}"; Flags: uninsdeletevalue

[Run]
Filename: "{app}\SmartPhoenixAgent.exe"; WorkingDir: "{app}"; Description: "Start Smart-Phoenix now"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; the whole app folder is ours: what the updater leaves behind (*.old, downloads) goes too
Type: filesandordirs; Name: "{app}"
; also the Start-with-Windows shortcut the tray menu may have added after install
Type: files; Name: "{userstartup}\Smart-Phoenix.lnk"

[Code]

procedure StyleWizard;
begin
  { Match the desktop application's midnight-blue / cyan / violet palette. }
  WizardForm.Color := $00130A06;
  { Modern Inno Setup draws several nested page surfaces; color each parent, not only the outer form. }
  WizardForm.MainPanel.Color := $00130A06;
  WizardForm.InnerPage.Color := $00130A06;
  WizardForm.OuterNotebook.Color := $00130A06;
  WizardForm.InnerNotebook.Color := $00130A06;
  WizardForm.Bevel.Color := $00301B12;
  WizardForm.Font.Name := 'Segoe UI';
  WizardForm.Font.Color := $00F5F7FF;
  WizardForm.PageNameLabel.Font.Name := 'Segoe UI';
  WizardForm.PageNameLabel.Font.Size := 13;
  WizardForm.PageNameLabel.Font.Style := [fsBold];
  WizardForm.PageNameLabel.Font.Color := $00F5F7FF;
  WizardForm.PageNameLabel.Color := $00130A06;
  WizardForm.PageDescriptionLabel.Font.Name := 'Segoe UI';
  WizardForm.PageDescriptionLabel.Font.Color := $00C9D8F2;
  WizardForm.PageDescriptionLabel.Color := $00130A06;
  WizardForm.DirEdit.Color := $001D1208;
  WizardForm.DirEdit.Font.Color := $00F5F7FF;
  WizardForm.ReadyMemo.Color := $001D1208;
  WizardForm.ReadyMemo.Font.Color := $00F5F7FF;
  WizardForm.ReadyMemo.BorderStyle := bsNone;
  WizardForm.NextButton.Font.Name := 'Segoe UI';
  WizardForm.NextButton.Font.Style := [fsBold];
  WizardForm.NextButton.Font.Color := $00FFFFFF;
  WizardForm.BackButton.Font.Name := 'Segoe UI';
  WizardForm.BackButton.Font.Color := $00D9E8FF;
  WizardForm.CancelButton.Font.Name := 'Segoe UI';
  WizardForm.CancelButton.Font.Color := $00D9E8FF;
end;

procedure InitializeWizard;
begin
  StyleWizard;
end;

procedure StopAgent;
var
  Code: Integer;
begin
  { a running agent holds SmartPhoenixAgent.exe; 128 means it was not running, which is fine }
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM SmartPhoenixAgent.exe', '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  StopAgent;
  Result := '';
end;

var
  AutostartPreselected: Boolean;

procedure CurPageChanged(CurPageID: Integer);
begin
  { a Start-with-Windows shortcut that is already there (made by the installer or by the tray menu) keeps its box ticked, once.
    Not in a silent run: Setup passes the tasks page there too, and this would undo an explicit /TASKS=!autostart }
  if (CurPageID = wpSelectTasks) and not AutostartPreselected and not WizardSilent then
  begin
    AutostartPreselected := True;
    if FileExists(ExpandConstant('{userstartup}\Smart-Phoenix.lnk')) then WizardSelectTasks('autostart');
  end;
end;

function KeepAutostart: Boolean;
begin
  // A silent install with neither /TASKS nor /MERGETASKS says nothing about it, so a shortcut that is already there stays.
  // Otherwise the box in the wizard (ticked from the start when the shortcut exists, see CurPageChanged) or the switch decides.
  if WizardSilent and (ExpandConstant('{param:TASKS|}') = '') and (ExpandConstant('{param:MERGETASKS|}') = '') then Result := True
  else Result := WizardIsTaskSelected('autostart');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  // installing with "Start Smart-Phoenix with Windows" unticked leaves no Startup shortcut, so unticking it on an upgrade turns it off
  if CurStep = ssInstall then
  begin
    Log('autostart kept: ' + IntToStr(Ord(KeepAutostart)) + ', task selected: ' + IntToStr(Ord(WizardIsTaskSelected('autostart'))));
    if not KeepAutostart then DeleteFile(ExpandConstant('{userstartup}\Smart-Phoenix.lnk'));
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then StopAgent;
end;
