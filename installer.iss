[Setup]
AppName=GitVeins
AppId=TimelineVisualizer
AppVersion=0.1.0
AppPublisher=InterCentury
DefaultDirName={autopf}\GitVeins
DefaultGroupName=GitVeins
OutputDir=release
#ifdef Standalone
OutputBaseFilename=GitVeins-Standalone-Setup
#else
OutputBaseFilename=GitVeins-Setup
#endif
LicenseFile=Icon & License\LICENSE
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\GitVeins.exe
#if FileExists(SourcePath + "Icon & License\icon.ico")
SetupIconFile=Icon & License\icon.ico
#endif

[InstallDelete]
; a normal setup over a standalone one must not keep using the old bundled runtime
Type: filesandordirs; Name: "{app}\WebView2Runtime"
; exe name used by earlier builds
Type: files; Name: "{app}\TimelineVisualizer.exe"

[Files]
Source: "build\publish\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\GitVeins"; Filename: "{app}\GitVeins.exe"
Name: "{autodesktop}\GitVeins"; Filename: "{app}\GitVeins.exe"

; normal setup only: a small Microsoft installer that downloads WebView2 if the PC does not have it
#define WV "MicrosoftEdgeWebview2Setup.exe"
#ifndef Standalone
#if FileExists(SourcePath + WV)
[Files]
Source: "{#WV}"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Run]
Filename: "{tmp}\{#WV}"; Parameters: "/silent /install"; StatusMsg: "Checking WebView2..."
#endif
#endif
