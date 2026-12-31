@echo off
rem Usage: add-webview2.cmd <output folder>
rem Unpacks Microsoft's "Fixed Version" WebView2 runtime into <output folder>\WebView2Runtime
setlocal
cd /d "%~dp0"
set "CAB="
for %%f in (Microsoft.WebView2.FixedVersionRuntime.*.x64.cab) do set "CAB=%%f"
if not defined CAB goto :missing
if exist build\webview2 rmdir /s /q build\webview2
mkdir build\webview2
echo Unpacking %CAB% ...
expand "%CAB%" -F:* build\webview2 >nul || exit /b 1
for /d %%d in (build\webview2\Microsoft.WebView2.FixedVersionRuntime.*) do move "%%d" "%~1\WebView2Runtime" >nul
if not exist "%~1\WebView2Runtime\msedgewebview2.exe" (echo The WebView2 package did not unpack correctly.& exit /b 1)
rmdir /s /q build\webview2
exit /b 0

:missing
echo.
echo WebView2 runtime package not found. Download it once:
echo   1. Open https://developer.microsoft.com/microsoft-edge/webview2/
echo   2. Under "Fixed Version", choose the newest version and x64, then download the .cab file.
echo   3. Put the .cab file next to build.cmd and run the build again.
echo.
exit /b 1
