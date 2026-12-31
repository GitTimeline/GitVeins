@echo off
setlocal
cd /d "%~dp0"
where dotnet >nul 2>nul || (echo Install the .NET 10 SDK first.& goto :fail)
set "PF86=%ProgramFiles(x86)%"
set "ISCC="
for %%r in ("%PF86%" "%ProgramFiles%" "%LOCALAPPDATA%\Programs") do (
  for /d %%d in ("%%~r\Inno Setup*") do if exist "%%d\ISCC.exe" set "ISCC=%%d\ISCC.exe"
)
if not defined ISCC for /f "delims=" %%i in ('where iscc 2^>nul') do set "ISCC=%%i"
if not defined ISCC (echo Inno Setup was not found.& goto :fail)
if exist build\publish rmdir /s /q build\publish
if exist release\GitVeins-Setup.exe del /q release\GitVeins-Setup.exe
if exist release\GitVeins-Standalone-Setup.exe del /q release\GitVeins-Standalone-Setup.exe
dotnet publish src\TimelineVisualizer.csproj -c Release --self-contained -o build\publish || goto :fail

rem ---- 1. normal setup (small) ----
set "WV=MicrosoftEdgeWebview2Setup.exe"
if exist "%WV%" goto :normal
echo Downloading the small WebView2 installer from Microsoft...
curl -L --fail -s -o "%WV%.part" "https://go.microsoft.com/fwlink/p/?LinkId=2124703" && ren "%WV%.part" "%WV%"
if exist "%WV%.part" del /q "%WV%.part"
if not exist "%WV%" echo WARNING: download failed. GitVeins-Setup.exe will not install WebView2 on PCs that lack it.

:normal
"%ISCC%" installer.iss || goto :fail

rem ---- 2. standalone setup (needs the Fixed Version .cab) ----
if not exist "Microsoft.WebView2.FixedVersionRuntime.*.x64.cab" goto :nocab
call add-webview2.cmd build\publish || goto :fail
"%ISCC%" /DStandalone installer.iss || goto :fail
echo.
echo Done. Both installers are in the "release" folder.
pause
exit /b 0

:nocab
echo.
echo WARNING: WebView2 .cab file not found, so GitVeins-Standalone-Setup.exe was NOT built.
echo Only GitVeins-Setup.exe is in the "release" folder.
echo To build the standalone one, download the Fixed Version x64 .cab from
echo https://developer.microsoft.com/microsoft-edge/webview2/ and put it next to this file.
pause
exit /b 0

:fail
pause
exit /b 1
