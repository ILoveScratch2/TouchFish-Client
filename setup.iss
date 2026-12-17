; ==================================================
; Actions 覆盖
#ifndef AppVersion
  #define AppVersion "0.5.2"
#endif
#ifndef BuildNumber
  #define BuildNumber "52"
#endif
#ifndef VersionInfoVersion
  #define VersionInfoVersion "0.5.2.52"
#endif
; ==================================================

[Setup]
AppName=TouchFish Client
AppVersion={#AppVersion}
AppPublisher=ILoveScratch2
AppPublisherURL=https://ilovescratch.us.ci
AppSupportURL=https://github.com/ILoveScratch2/TouchFish-Client/issues
AppUpdatesURL=https://github.com/ILoveScratch2/TouchFish-Client/releases
AppCopyright=Copyright © 2026 ILoveScratch2
VersionInfoVersion={#VersionInfoVersion}
UninstallDisplayName=TouchFish Client
UninstallDisplayIcon={app}\touchfish_client.exe

DefaultDirName={commonpf}\TouchFish Client
DefaultGroupName=TouchFish Client
; 复用已有安装目录
UsePreviousAppDir=yes

OutputDir=.\Installer
OutputBaseFilename=windows-x86_64-setup
SetupIconFile=.\windows\runner\resources\app_icon.ico

Compression=lzma2/ultra64
SolidCompression=yes
LZMAUseSeparateProcess=yes
LZMANumBlockThreads=4

; 关闭仍在运行
CloseApplications=force

ArchitecturesAllowed=x64compatible
PrivilegesRequired=admin

[Files]
Source: ".\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "*.msix"

[Icons]
Name: "{group}\TouchFish Client"; Filename: "{app}\touchfish_client.exe";IconFilename: "{app}\touchfish_client.exe"
Name: "{group}\{cm:UninstallProgram,TouchFish Client}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\TouchFish Client"; Filename: "{app}\touchfish_client.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Run]
Filename: "{app}\touchfish_client.exe"; Description: "Launch TouchFish Client"; Flags: nowait postinstall skipifsilent
; 应用内静默升级时，Setup 会关掉旧实例，重新拉起新版本
; Flutter Windows runner 不调用 RegisterApplicationRestart，Restart Manager 不会自动重启
Filename: "{app}\touchfish_client.exe"; Flags: nowait runasoriginaluser skipifnotsilent

[Code]
const
  AppImageName = 'touchfish_client.exe';

/// 判断 touchfish_client.exe 是否仍在运行
function IsAppRunning: Boolean;
var
  ResultCode: Integer;
begin
  Result :=
    Exec(
      'cmd.exe',
      '/C tasklist /FI "IMAGENAME eq ' + AppImageName + '" /NH | find /I "' +
        AppImageName + '" > NUL',
      '',
      SW_HIDE,
      ewWaitUntilTerminated,
      ResultCode
    ) and (ResultCode = 0);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  I: Integer;
  ResultCode: Integer;
begin
  Result := '';
  if not IsAppRunning then
    Exit;

  Log(AppImageName + ' is still running; waiting for it to exit');
  for I := 1 to 10 do
  begin
    Sleep(500);
    if not IsAppRunning then
      Exit;
  end;

  Log(AppImageName + ' did not exit in time; force terminating it');
  Exec(
    ExpandConstant('{sys}\taskkill.exe'),
    '/F /T /IM ' + AppImageName,
    '',
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode
  );
end;

[UninstallDelete]
; 保留用户数据（{userappdata}\ILoveScratch2\TouchFish Client）
Type: files; Name: "{group}\TouchFish Client.lnk" ;
Type: files; Name: "{autodesktop}\TouchFish Client.lnk" ;
